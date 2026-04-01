# Naked OpenTelemetry Astronomy Shop

A fully functional e-commerce microservices demo application, based on the
[OpenTelemetry Astronomy Shop](https://github.com/open-telemetry/opentelemetry-demo) v2.2.0,
with **all OpenTelemetry instrumentation and observability backends removed**.

This "naked" version is designed as a clean baseline for testing your own
observability agents and instrumentation tools.

## What Was Removed

- All OpenTelemetry SDK dependencies from every service's source code
- All OTel Collector, Jaeger, Grafana, Prometheus, and OpenSearch services
- All `OTEL_*` environment variables
- All profiling libraries (Pyroscope)
- OTel Java agent, Python auto-instrumentation, .NET CLR profiler hooks
- Envoy OTel tracing, Nginx OTel module

## What Remains

A working e-commerce app with ~18 microservices across Go, Python, Java,
.NET, Node.js, Rust, PHP, Ruby, C++, and Kotlin — plus Redis/Valkey, Kafka,
PostgreSQL, and a feature flag service.

## Deployment

### Helm (K3s / Kubernetes)

```bash
helm install naked-demo ./helm/ --create-namespace --namespace otel-demo
```

### Docker Compose

```bash
docker compose up -d
```

## Services

| Service | Language | Description |
|---------|----------|-------------|
| frontend | TypeScript/Next.js | Web UI |
| frontend-proxy | Envoy | Reverse proxy |
| ad | Java | Ad service |
| cart | .NET | Shopping cart |
| checkout | Go | Order processing |
| currency | C++ | Currency conversion |
| email | Ruby | Email notifications |
| fraud-detection | Kotlin | Fraud analysis |
| image-provider | Nginx | Product images |
| load-generator | Python/Locust | Traffic simulation |
| llm | Python | LLM service |
| payment | Node.js | Payment processing |
| product-catalog | Go | Product data |
| product-reviews | Python | Product reviews |
| quote | PHP | Shipping quotes |
| recommendation | Python | Recommendations |
| shipping | Rust | Shipping service |
| accounting | .NET | Order accounting |
| flagd | — | Feature flags |
| flagd-ui | Elixir | Feature flag UI |

## Infrastructure

- **Valkey/Redis** — Cart storage
- **Kafka** — Event streaming (checkout → accounting, fraud-detection)
- **PostgreSQL** — Product catalog, flagd-ui data

## Based On

[OpenTelemetry Astronomy Shop](https://github.com/open-telemetry/opentelemetry-demo) v2.2.0
