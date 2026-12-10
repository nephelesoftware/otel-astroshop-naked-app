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
# An npm lock file names optional peers of its packages (Next.js declares @opentelemetry/api as one); only
# a package actually installed ("node_modules/<name>") counts there.
hits=$(grep -nEH "$lib" $(printf '%s\n' $deps | grep -v 'package-lock\.json$') 2>/dev/null | grep -v 'go\.sum')
locks=$(printf '%s\n' $deps | grep 'package-lock\.json$')
[ -n "$locks" ] && hits="$hits$(grep -nEH '"node_modules/(.*/)?(@opentelemetry/|opentelemetry|dd-trace|newrelic|elastic-apm|@sentry/|signalfx)' $locks)"
[ -n "$hits" ] && report "telemetry library listed:"$'\n'"$hits"

# 2. Agents or auto-instrumentation in Dockerfiles.
hits=$(git ls-files 'src/**Dockerfile*' | xargs grep -nEiH 'javaagent|opentelemetry|otel-|otel_|auto-instrumentation|nginx-otel|ngx_otel|ddtrace|newrelic' | grep -viE 'copyright|opentelemetry-demo')
[ -n "$hits" ] && report "agent or instrumentation in a Dockerfile:"$'\n'"$hits"

# 3. Exporter settings handed to the services.
hits=$(grep -nEH 'OTEL_|OTLP|_EXPORTER_|jaeger|zipkin|otel-collector|otelcol' docker-compose.yml .env .env.override helm/values.yaml helm/templates/*.yaml 2>/dev/null)
[ -n "$hits" ] && report "exporter setting in compose/helm:"$'\n'"$hits"

# 4. App images must be built here, never pulled.
for key in IMAGE_NAME FLAGD_IMAGE POSTGRES_IMAGE VALKEY_IMAGE; do grep -q "^$key=localhost:5000/" .env || report ".env $key is not in the local registry (localhost:5000)"; done
built=$(grep -cE '^\s+build:' docker-compose.yml); nopull=$(grep -cE '^\s+pull_policy: build' docker-compose.yml)
[ "$built" = "$nopull" ] || report "docker-compose: $built built services but only $nopull have pull_policy: build"
grep -qE 'cache_from' docker-compose.yml && report "docker-compose: cache_from pulls build cache from a registry"
hits=$(grep -nE 'repository:' helm/values.yaml | grep -v 'repository: localhost:5000/')
[ -n "$hits" ] && report "helm: image not from the local registry (localhost:5000):"$'\n'"$hits"

# 5. The Helm chart's copies of the database setup and the feature flags must match the ones compose uses.
for f in init.sql monitor-password.sh; do
  cmp -s src/postgresql/$f helm/files/$f || report "helm/files/$f differs from src/postgresql/$f"
done
cmp -s src/flagd/demo.flagd.json helm/files/demo.flagd.json || report "helm/files/demo.flagd.json differs from src/flagd/demo.flagd.json"

[ $fail = 0 ] && echo "naked: OK"
exit $fail
