param(
    [ValidateRange(1, 10000)]
    [int]$Threads = 5,
    [ValidateRange(1, 3600)]
    [int]$RampUpSeconds = 5,
    [ValidateRange(1, 86400)]
    [int]$DurationSeconds = 30,
    [ValidateNotNullOrEmpty()]
    [string]$HostName = "localhost",
    [ValidateRange(1, 65535)]
    [int]$Port = 8080,
    [string]$JMeterHome = $env:JMETER_HOME
)

$ErrorActionPreference = "Stop"
$baseUrl = "http://${HostName}:$Port"
$healthUrl = "$baseUrl/actuator/health"

try {
    $healthResponse = Invoke-WebRequest -Uri $healthUrl -TimeoutSec 5 -UseBasicParsing
} catch {
    throw "Gateway health check failed at $healthUrl. Start the items service, orders service, and gateway before running JMeter. $($_.Exception.Message)"
}

if ($healthResponse.StatusCode -ne 200) {
    throw "Gateway health check returned HTTP $($healthResponse.StatusCode) at $healthUrl."
}

if ($JMeterHome) {
    $jmeterExecutable = Join-Path $JMeterHome "bin\jmeter.bat"
    if (-not (Test-Path -LiteralPath $jmeterExecutable -PathType Leaf)) {
        throw "JMeter was not found at '$jmeterExecutable'. Set JMETER_HOME to the JMeter installation directory."
    }
} else {
    $jmeterCommand = Get-Command "jmeter" -ErrorAction SilentlyContinue
    if ($null -eq $jmeterCommand) {
        throw "JMeter is not on PATH. Install Apache JMeter 5.6.3 or later, or set JMETER_HOME."
    }
    $jmeterExecutable = $jmeterCommand.Source
}

$projectRoot = Split-Path -Parent $PSScriptRoot
$testPlan = Join-Path $PSScriptRoot "api-performance.jmx"
$runDirectory = Join-Path $PSScriptRoot ("results\" + (Get-Date -Format "yyyyMMdd-HHmmss-fff"))
$resultsFile = Join-Path $runDirectory "results.jtl"
$reportDirectory = Join-Path $runDirectory "html-report"

New-Item -ItemType Directory -Path $runDirectory -Force | Out-Null

Push-Location $projectRoot
try {
    & $jmeterExecutable `
        -n `
        -t $testPlan `
        -l $resultsFile `
        -e `
        -o $reportDirectory `
        "-Jhost=$HostName" `
        "-Jport=$Port" `
        "-Jthreads=$Threads" `
        "-Jrampup=$RampUpSeconds" `
        "-Jduration=$DurationSeconds"

    if ($LASTEXITCODE -ne 0) {
        throw "JMeter exited with code $LASTEXITCODE."
    }
} finally {
    Pop-Location
}

Write-Host "JMeter results: $resultsFile"
Write-Host "HTML dashboard: $(Join-Path $reportDirectory 'index.html')"
