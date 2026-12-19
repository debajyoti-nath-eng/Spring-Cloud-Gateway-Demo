# Architecture

## Overview

This repository is a small, three-process Spring Boot example. The Maven root
aggregates the applications and manages shared dependency versions; each
application is built and started as its own module.

| Component | Framework | Port |
| --- | --- | --- |
| Gateway | Spring Boot 3.5.7 with Spring Cloud Gateway 2025.0.3 WebFlux | `8080` |
| Items service | Spring Boot 3.5.7 with Spring MVC | `8282` |
| Orders service | Spring Boot 3.5.7 with Spring MVC | `8283` |

```text
                         GET /api/items[/...]
Client ── HTTP ──> Gateway (:8080) ─────────────> Items service (:8282)
                       │
                       └── GET /api/orders[/...] ──> Orders service (:8283)
```

The gateway is the public entry point in the example. Both services can also be
called directly on their own ports. No discovery server, database, or
service-to-service call is configured.

All applications require Java 21. Maven 3.6 or newer is required for the reactor
build. The gateway and services are independent processes: a route can be
unavailable if its downstream process is not running, and the gateway does not
implement load balancing or automatic service discovery.

## Application responsibilities

| Application | Module | Responsibilities |
| --- | --- | --- |
| Gateway | `gateway/` | Matches request paths to downstream URLs and exposes its health endpoint |
| Items service | `items-service/` | Lists and looks up sample items |
| Orders service | `orders-service/` | Lists and looks up sample orders |

The items and orders applications use Spring MVC (`spring-boot-starter-web`).
The gateway uses Spring Cloud Gateway WebFlux. Keeping these dependencies in
their respective module POMs avoids bringing the gateway stack into the REST
services.

## Request routing

Gateway route definitions are in
[`gateway/src/main/resources/application.yml`](../gateway/src/main/resources/application.yml).
Routes preserve the original request path; there is no path rewrite or prefix
stripping.

| Gateway path | Default downstream URL | Service endpoint |
| --- | --- | --- |
| `/api/items` and `/api/items/**` | `http://localhost:8282` | `items-service` |
| `/api/orders` and `/api/orders/**` | `http://localhost:8283` | `orders-service` |

For example, `GET http://localhost:8080/api/items/1` is forwarded to
`GET http://localhost:8282/api/items/1`. The gateway health endpoint is
`GET http://localhost:8080/actuator/health`.

The downstream base URLs can be changed without editing the route configuration:

| Environment variable | Default |
| --- | --- |
| `ITEMS_SERVICE_URL` | `http://localhost:8282` |
| `ORDERS_SERVICE_URL` | `http://localhost:8283` |

The service ports and application names are set in each service's
`application.yml`.

## Startup and runtime boundaries

Start the items service and orders service before exercising the gateway routes:

1. `items-service` binds to `8282` and registers `items-service` as its application name.
2. `orders-service` binds to `8283` and registers `orders-service` as its application name.
3. `gateway` binds to `8080`, loads two static route definitions, and forwards matching paths.

The gateway exposes only the `health` actuator endpoint. It does not expose
routes or environment information through actuator endpoints.

## REST API behavior

Both APIs currently expose read-only endpoints backed by fixed in-memory sample
lists:

| Service | Method and path | Result |
| --- | --- | --- |
| Items | `GET /api/items` | JSON array of sample items |
| Items | `GET /api/items/{id}` | JSON item or `404 Not Found` |
| Orders | `GET /api/orders` | JSON array of sample orders |
| Orders | `GET /api/orders/{id}` | JSON order or `404 Not Found` |

These are illustrative endpoints, not persistent catalog or order management:
there are no write operations, data validation rules, database repositories,
authentication, or authorization configured.

## Build and run

Run each command from the repository root in a separate terminal:

```shell
mvn -pl items-service spring-boot:run
mvn -pl orders-service spring-boot:run
mvn -pl gateway spring-boot:run
```

To run all module tests:

```shell
mvn test
```

The gateway tests check configured destination URLs and ensure route predicates
do not overlap. The service tests check list, lookup, and not-found behavior
using MockMvc without starting a network server.

Cucumber with REST Assured also tests the items and orders APIs over HTTP. Each
suite starts its Spring Boot service on a random local port and covers list,
lookup, and not-found responses.

The test stack uses JUnit Jupiter and Mockito through Spring Boot's test
starter. A JUnit 4 PowerMock test in `items-service` exercises
delegation to the static Spring Boot startup method; PowerMock does not support
JUnit Jupiter, so that one test runs through the JUnit Vintage engine. Prefer
Mockito for new tests. Run `mvn verify` to write JaCoCo HTML/XML reports to
`<module>/target/site/jacoco/`.

## Performance testing

`performance/api-performance.jmx` is an Apache JMeter plan for the four GET
routes exposed by the gateway. It uses JMeter properties for the gateway host
and port, thread count, ramp-up period, and duration. The PowerShell runner
checks `/actuator/health`, invokes JMeter in non-GUI mode, and generates a
timestamped `.jtl` result file and HTML dashboard in `performance/results/`.
The items service, orders service, and gateway must be running before the plan
is started; this test targets a local demo deployment, not production.
