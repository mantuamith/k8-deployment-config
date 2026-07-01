{{- define "common.labels" -}}
app.kubernetes.io/name: {{ .name }}
app.kubernetes.io/version: {{ .version }}
{{- end }}

{{- define "common.deployment" -}}
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .name }}
  labels:
    {{- include "common.labels" . | nindent 4 }}
spec:
  replicas: {{ .replicaCount }}
  selector:
    matchLabels:
      app: {{ .name }}
  template:
    metadata:
      labels:
        app: {{ .name }}
    spec:
      containers:
        - name: {{ .name }}
          image: "{{ .image.repository }}:{{ .image.tag }}"
          imagePullPolicy: {{ .image.pullPolicy }}
          ports:
            - containerPort: {{ .containerPort }}
          {{- if .secrets }}
          envFrom:
          {{- range $secret := .secrets }}
            - secretRef:
                name: {{ $secret }}
          {{- end }}
          {{- end }}
      {{- if .pvc }}
      volumes:
        - name: {{ .pvc.name }}
          persistentVolumeClaim:
            claimName: {{ .pvc.claimName }}
      {{- end }}
      imagePullSecrets:
        - name: {{ .imagePullSecret }}
{{- end }}

{{- define "common.service" -}}
apiVersion: v1
kind: Service
metadata:
  name: {{ .name }}
  labels:
    {{- include "common.labels" . | nindent 4 }}
spec:
  type: {{ .service.type }}
  selector:
    app: {{ .name }}
  ports:
    - port: {{ .service.port }}
      targetPort: {{ .containerPort }}
{{- end }}

{{- define "common.pvc" -}}
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: {{ .name }}
  labels:
    app: {{ .name }}
spec:
  accessModes:
    {{- range .accessModes }}
    - {{ . }}
    {{- end }}
  resources:
    requests:
      storage: {{ .storage }}
{{- end }}


{{- define "common.ingress" -}}
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: {{ .name }}
  annotations:
    nginx.ingress.kubernetes.io/use-regex: "true"
    nginx.ingress.kubernetes.io/backend-protocol: "HTTP"
spec:
  ingressClassName: nginx
  {{- if .tlsSecret }}
  tls:
  - hosts:
    - {{ .host }}
    secretName: {{ .tlsSecret }}
  {{- end }}
  rules:
  - host: {{ .host }}
    http:
      paths:
      - path: {{ .path }}(/|$)(.*)
        pathType: ImplementationSpecific
        backend:
          service:
            name: {{ .service }}
            port:
              number: {{ .port }}
{{- end }}
