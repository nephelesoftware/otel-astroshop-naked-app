#!/usr/bin/env bash
# Fails if the shop is no longer "naked": any OpenTelemetry (or other tracing vendor) library,
# agent, exporter setting, or an app image that would be pulled from a registry instead of built here.
set -u
cd "$(dirname "$0")/.."
fail=0
report() { echo "NOT NAKED: $1"; fail=1; }

# 1. Telemetry libraries in any dependency file or lock file.
deps=$(git ls-files 'src/**/package.json' 'src/**/package-lock.json' 'src/**/*.csproj' 'src/**/packages.lock.json' \
  'src/**/build.gradle' 'src/**/build.gradle.kts' 'src/**/go.mod' 'src/**/Cargo.toml' 'src/**/Cargo.lock' \
  'src/**/CMakeLists.txt' 'src/**/Gemfile' 'src/**/Gemfile.lock' 'src/**/composer.json' 'src/**/composer.lock' \
  'src/**/requirements*.txt' 'src/**/pyproject.toml' 'src/**/mix.exs' 'src/**/mix.lock')
lib='@opentelemetry/|"opentelemetry|opentelemetry-(api|sdk|instrument|exporter|distro)|OpenTelemetry\.(Instrumentation|Exporter|AutoInstrumentation|Extensions)|io\.opentelemetry|go\.opentelemetry\.io/otel|^opentelemetry|opentelemetry_|dd-trace|ddtrace|newrelic|elastic-apm|elasticapm|@sentry/|sentry-sdk|signalfx|dynatrace|appdynamics'
hits=$(grep -nEH "$lib" $deps 2>/dev/null | grep -v 'go\.sum')
[ -n "$hits" ] && report "telemetry library listed:"$'\n'"$hits"

# 2. Agents or auto-instrumentation in Dockerfiles.
hits=$(git ls-files 'src/**Dockerfile*' | xargs grep -nEiH 'javaagent|opentelemetry|otel-|otel_|auto-instrumentation|nginx-otel|ngx_otel|ddtrace|newrelic' | grep -viE 'copyright|opentelemetry-demo')
[ -n "$hits" ] && report "agent or instrumentation in a Dockerfile:"$'\n'"$hits"

# 3. Exporter settings handed to the services.
hits=$(grep -nEH 'OTEL_|OTLP|_EXPORTER_|jaeger|zipkin|otel-collector|otelcol' docker-compose.yml .env .env.override helm/values.yaml helm/templates/*.yaml 2>/dev/null)
[ -n "$hits" ] && report "exporter setting in compose/helm:"$'\n'"$hits"

# 4. App images must be built here, never pulled.
grep -q '^IMAGE_NAME=localhost/' .env || report ".env IMAGE_NAME is not a local name"
built=$(grep -cE '^\s+build:' docker-compose.yml); nopull=$(grep -cE '^\s+pull_policy: build' docker-compose.yml)
[ "$built" = "$nopull" ] || report "docker-compose: $built built services but only $nopull have pull_policy: build"
grep -qE 'cache_from' docker-compose.yml && report "docker-compose: cache_from pulls build cache from a registry"
hits=$(grep -nE 'repository:' helm/values.yaml | grep -vE 'localhost/naked-otel-demo/|ghcr.io/open-feature/flagd|repository: postgres$|repository: valkey/valkey$|repository: busybox$')
[ -n "$hits" ] && report "helm: unexpected image source:"$'\n'"$hits"

[ $fail = 0 ] && echo "naked: OK"
exit $fail
