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

Every image comes from a **local registry on the host** (`localhost:5000`). App images are
**built from this repo** and pushed there; they are never pulled from any public registry, so no
instrumented upstream image can slip in. The four third-party images (flagd, postgres, valkey,
busybox) are copied into the local registry once. Check the repo is still naked with:

```bash
./scripts/check-naked.sh
```

### 1. Local registry

```bash
docker run -d --name local-registry --restart=always -p 127.0.0.1:5000:5000 \
  -v /data/registry:/var/lib/registry registry:2
# copy the third-party images in once
for pair in ghcr.io/open-feature/flagd:v0.12.8=open-feature/flagd:v0.12.8 postgres:16=library/postgres:16 \
            valkey/valkey:8.1.3-alpine=valkey/valkey:8.1.3-alpine busybox:1.37=library/busybox:1.37; do
  src=${pair%%=*}; dst=localhost:5000/${pair#*=}
  docker pull "$src" && docker tag "$src" "$dst" && docker push "$dst"
done
```

### 2. Build and push the app images

```bash
make build                                  # every service has pull_policy: build
docker compose --env-file .env --env-file .env.override push
```

### 3a. Kubernetes (K3s) with Helm

Make the cluster pull only from the local registry. For K3s:

```yaml
# /etc/rancher/k3s/registries.yaml
mirrors:
  "*":
    endpoint: ["http://127.0.0.1:5000"]
# /etc/rancher/k3s/config.yaml
disable-default-registry-endpoint: true
```

```bash
helm install naked-demo ./helm/ --create-namespace --namespace otel-demo
```

### 3b. Docker Compose

```bash
make start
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
