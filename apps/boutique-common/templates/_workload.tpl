{{/* Deployment do serviço. */}}
{{- define "boutique-common.deployment" -}}
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "boutique-common.name" . }}
  namespace: {{ .Values.global.namespace }}
  labels:
    {{- include "boutique-common.labels" . | nindent 4 }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      {{- include "boutique-common.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "boutique-common.labels" . | nindent 8 }}
    spec:
      automountServiceAccountToken: false  # os serviços não falam com a API do Kubernetes
      terminationGracePeriodSeconds: {{ .Values.terminationGracePeriodSeconds | default 5 }}
      securityContext:
        {{- include "boutique-common.podSecurityContext" . | nindent 8 }}
      containers:
        - name: {{ include "boutique-common.name" . }}
          image: {{ include "boutique-common.image" . }}
          imagePullPolicy: {{ .Values.image.pullPolicy | default "IfNotPresent" }}
          {{- with .Values.containerPort }}
          ports:
            - containerPort: {{ . }}
          {{- end }}
          {{- with .Values.env }}
          env:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- if .Values.probes.enabled }}
          {{- include "boutique-common.probes" . | nindent 10 }}
          {{- end }}
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
          securityContext:
            {{- include "boutique-common.containerSecurityContext" . | nindent 12 }}
{{- end -}}
