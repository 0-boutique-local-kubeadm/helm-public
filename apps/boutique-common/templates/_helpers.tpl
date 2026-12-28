{{/* Nome, rótulos, imagem e contextos de segurança comuns. */}}

{{- define "boutique-common.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "boutique-common.labels" -}}
app.kubernetes.io/name: {{ include "boutique-common.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: online-boutique
app: {{ include "boutique-common.name" . }}
{{- end -}}

{{- define "boutique-common.selectorLabels" -}}
app: {{ include "boutique-common.name" . }}
{{- end -}}

{{/* Imagem: <global.imageRepository>:<image.tag>. A tag traz o serviço e o commit (ex.: prod-svc-frontend-b769eda). */}}
{{- define "boutique-common.image" -}}
{{- printf "%s:%s" (required "global.imageRepository é obrigatório" .Values.global.imageRepository) (required "image.tag é obrigatório" .Values.image.tag) -}}
{{- end -}}

{{/* Contexto de segurança do pod: não roda como root e usa o perfil seccomp padrão do runtime. */}}
{{- define "boutique-common.podSecurityContext" -}}
{{- $s := .Values.podSecurityContext | default dict -}}
runAsNonRoot: {{ $s.runAsNonRoot | default true }}
runAsUser: {{ $s.runAsUser | default 1000 }}
runAsGroup: {{ $s.runAsGroup | default 1000 }}
fsGroup: {{ $s.fsGroup | default 1000 }}
seccompProfile:
  type: RuntimeDefault
{{- end -}}

{{/* Contexto de segurança do contêiner: sem escalada de privilégio, sistema de arquivos só de leitura, sem capabilities. */}}
{{- define "boutique-common.containerSecurityContext" -}}
{{- $s := .Values.containerSecurityContext | default dict -}}
allowPrivilegeEscalation: {{ $s.allowPrivilegeEscalation | default false }}
readOnlyRootFilesystem: {{ if hasKey $s "readOnlyRootFilesystem" }}{{ $s.readOnlyRootFilesystem }}{{ else }}true{{ end }}
capabilities:
  drop:
    - ALL
{{- end -}}

{{/* Ação da sonda conforme probes.type: grpc (padrão dos serviços), http (frontend) ou tcp. */}}
{{- define "boutique-common.probeAction" -}}
{{- $p := .Values.probes -}}
{{- if eq $p.type "grpc" }}
grpc:
  port: {{ .Values.containerPort }}
{{- else if eq $p.type "http" }}
httpGet:
  path: {{ $p.path }}
  port: {{ .Values.containerPort }}
  {{- with $p.httpHeaders }}
  httpHeaders:
    {{- toYaml . | nindent 4 }}
  {{- end }}
{{- else }}
tcpSocket:
  port: {{ .Values.containerPort }}
{{- end }}
{{- end -}}

{{/* Sondas de prontidão (readiness) e de vida (liveness). */}}
{{- define "boutique-common.probes" -}}
{{- $p := .Values.probes -}}
readinessProbe:
  {{- include "boutique-common.probeAction" . | trim | nindent 2 }}
  initialDelaySeconds: {{ $p.readinessInitialDelay | default 10 }}
  periodSeconds: {{ $p.periodSeconds | default 10 }}
livenessProbe:
  {{- include "boutique-common.probeAction" . | trim | nindent 2 }}
  initialDelaySeconds: {{ $p.livenessInitialDelay | default 15 }}
  periodSeconds: {{ $p.periodSeconds | default 10 }}
{{- end -}}

{{/* Junta todos os recursos num fluxo YAML. Um chart de biblioteca não instala os próprios templates:
     o chart do serviço chama este template uma vez, em templates/manifests.yaml. */}}
{{- define "boutique-common.renderManifests" -}}
{{- $ctx := . -}}
{{- $parts := list -}}
{{- with include "boutique-common.deployment" $ctx | trim }}{{- $parts = append $parts . }}{{- end }}
{{- with include "boutique-common.service" $ctx | trim }}{{- $parts = append $parts . }}{{- end }}
{{- with include "boutique-common.ingress" $ctx | trim }}{{- $parts = append $parts . }}{{- end }}
{{- join "\n---\n" $parts -}}
{{- end -}}
