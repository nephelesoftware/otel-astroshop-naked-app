{{/*
Common labels
*/}}
{{- define "naked-otel-demo.labels" -}}
app.kubernetes.io/version: "2.1.3"
app.kubernetes.io/part-of: opentelemetry-demo
{{- end }}

{{/*
Namespace helper
*/}}
{{- define "naked-otel-demo.namespace" -}}
{{- .Values.namespace | default "otel-demo" -}}
{{- end }}
