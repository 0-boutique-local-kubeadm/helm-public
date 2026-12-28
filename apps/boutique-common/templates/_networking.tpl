{{/* Service interno do serviço (ClusterIP). */}}
{{- define "boutique-common.service" -}}
{{- if .Values.service.enabled -}}
apiVersion: v1
kind: Service
metadata:
  name: {{ include "boutique-common.name" . }}
  namespace: {{ .Values.global.namespace }}
  labels:
    {{- include "boutique-common.labels" . | nindent 4 }}
spec:
  type: {{ .Values.service.type | default "ClusterIP" }}
  selector:
    {{- include "boutique-common.selectorLabels" . | nindent 4 }}
  ports:
    - name: {{ .Values.service.portName | default "grpc" }}
      port: {{ .Values.service.port }}
      targetPort: {{ .Values.service.targetPort | default .Values.containerPort }}
      protocol: TCP
{{- end -}}
{{- end -}}

{{/* Ingress (entrada HTTP de fora do cluster), atendido pelo controlador da classe global.ingressClassName. */}}
{{- define "boutique-common.ingress" -}}
{{- if .Values.ingress.enabled -}}
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ include "boutique-common.name" . }}
  namespace: {{ .Values.global.namespace }}
  labels:
    {{- include "boutique-common.labels" . | nindent 4 }}
spec:
  ingressClassName: {{ .Values.global.ingressClassName | default "traefik" }}
  rules:
    - host: {{ required "ingress.host é obrigatório" .Values.ingress.host | quote }}
      http:
        paths:
          - path: {{ .Values.ingress.path | default "/" }}
            pathType: {{ .Values.ingress.pathType | default "Prefix" }}
            backend:
              service:
                name: {{ include "boutique-common.name" . }}
                port:
                  number: {{ .Values.service.port }}
{{- end -}}
{{- end -}}
