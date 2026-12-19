# Spring Cloud Gateway Demo

A Spring Cloud Gateway application with independently runnable items and orders
REST services. The gateway forwards each API path to the matching service.
See [the architecture guide](docs/architecture.md) for component responsibilities,
request flow, configuration, and current demo limitations.

## Technology and versions

- Java 21
- Spring Boot 3.5.7
- Spring Cloud 2025.0.3
- Maven 3.6 or newer
- Spring MVC for the two downstream REST services
- Spring Cloud Gateway WebFlux for the gateway

## Prerequisites

- JDK 21 and `JAVA_HOME` configured
- Maven 3.6 or newer
- The `8282`, `8283`, and `8080` ports available

## Run

From the repository root, start each application in a separate terminal:

```shell
mvn -pl items-service spring-boot:run
mvn -pl orders-service spring-boot:run
mvn -pl gateway spring-boot:run
```

The gateway listens on port `8080`, the items service on `8282`, and the orders
service on `8283`. Change downstream service URLs with `ITEMS_SERVICE_URL` and
`ORDERS_SERVICE_URL`:

```powershell
$env:ITEMS_SERVICE_URL = "http://localhost:8282"
$env:ORDERS_SERVICE_URL = "http://localhost:8283"
mvn -pl gateway spring-boot:run
```

## Routes

Base URL: `http://localhost:8080`

| Method | Path | Description |
| --- | --- | --- |
| `GET` | `/api/items` | List items |
| `GET` | `/api/items/{id}` | Get an item by ID |
| `GET` | `/api/orders` | List orders |
| `GET` | `/api/orders/{id}` | Get an order by ID |
| `GET` | `/actuator/health` | Check gateway health |

The gateway forwards `/api/items/**` to the items service and `/api/orders/**`
to the orders service. The services return sample in-memory data. For example:

```shell
curl http://localhost:8080/api/items
curl http://localhost:8080/api/orders/1001
```

Unknown item and order IDs return `404 Not Found`.

The downstream services do not currently expose health endpoints or service
discovery metadata. Use the gateway health endpoint for the gateway process:

```shell
curl http://localhost:8080/actuator/health
```

## Project layout

| Module | Responsibility |
| --- | --- |
| `gateway/` | Reactive gateway routes, port `8080`, and health endpoint |
| `items-service/` | Sample items REST API, port `8282` |
| `orders-service/` | Sample orders REST API, port `8283` |

Each module declares its own application dependencies. The root Maven project
manages shared versions and aggregates the modules.

## Test

```shell
mvn test
```

The gateway tests verify route destinations and path predicates. The items and
orders tests verify list, lookup, and not-found behavior with Spring MockMvc.
Cucumber/REST Assured integration scenarios also exercise each service through
its embedded HTTP server on a random port, covering list, lookup, and not-found
responses.
The test suite also demonstrates Mockito static mocking and PowerMock's JUnit 4
runner for application startup delegation. PowerMock is used only in the items
service test; new tests should prefer Mockito.

Run `mvn verify` to execute tests and generate JaCoCo coverage reports under
each module's `target/site/jacoco/` directory. Open
`target/site/jacoco/index.html` in a module directory to view its report.

## API performance test

The JMeter plan in `performance/api-performance.jmx` exercises the four
read-only items and orders routes through the gateway. Install Apache JMeter
5.6.3 or newer and set `JMETER_HOME` to its installation directory (or add
JMeter's `bin` directory to `PATH`). Start the items service, orders service,
and gateway, then run from the repository root in PowerShell:

```powershell
.\performance\run-jmeter.ps1 -Threads 20 -RampUpSeconds 10 -DurationSeconds 60
```

The runner checks gateway health before starting and saves the raw JMeter
results plus an HTML dashboard under a unique `performance/results/` directory.
Open that run's `html-report/index.html` to review throughput, response times,
and errors. Use lower thread counts for a local baseline and increase gradually;
do not point this demo load plan at a production service.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for
the full license text. Third-party libraries and tools are subject to their
respective licenses.
