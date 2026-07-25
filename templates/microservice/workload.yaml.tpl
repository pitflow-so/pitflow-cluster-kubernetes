apiVersion: apps/v1
kind: Deployment
metadata:
  name: pitflow-${SERVICE_NAME}
  namespace: pitflow
  labels:
    app.kubernetes.io/name: pitflow-${SERVICE_NAME}
    app.kubernetes.io/instance: pitflow-${SERVICE_NAME}
    app.kubernetes.io/component: ${COMPONENT}
    app.kubernetes.io/part-of: pitflow
    app.kubernetes.io/managed-by: github-actions
spec:
  replicas: 1
  selector:
    matchLabels:
      app.kubernetes.io/name: pitflow-${SERVICE_NAME}
      app.kubernetes.io/instance: pitflow-${SERVICE_NAME}
  template:
    metadata:
      labels:
        app.kubernetes.io/name: pitflow-${SERVICE_NAME}
        app.kubernetes.io/instance: pitflow-${SERVICE_NAME}
        app.kubernetes.io/component: ${COMPONENT}
        app.kubernetes.io/part-of: pitflow
        app.kubernetes.io/managed-by: github-actions
        tags.datadoghq.com/env: producao
        tags.datadoghq.com/service: pitflow-${SERVICE_NAME}
        tags.datadoghq.com/version: ${IMAGE_VERSION}
      annotations:
        admission.datadoghq.com/java-lib.version: latest
    spec:
      containers:
        - name: pitflow-${SERVICE_NAME}
          image: ${CONTAINER_IMAGE}
          ports:
            - name: http
              containerPort: 8080
          resources:
            requests:
              cpu: ${CPU_REQUEST}
              memory: ${MEMORY_REQUEST}
            limits:
              cpu: ${CPU_LIMIT}
              memory: ${MEMORY_LIMIT}
          startupProbe:
            httpGet:
              path: /actuator/health
              port: http
            failureThreshold: 18
            periodSeconds: 10
            timeoutSeconds: 5
          readinessProbe:
            httpGet:
              path: /actuator/health
              port: http
            periodSeconds: 10
            failureThreshold: 3
            timeoutSeconds: 5
          livenessProbe:
            httpGet:
              path: /actuator/health
              port: http
            periodSeconds: 15
            failureThreshold: 3
            timeoutSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: pitflow-${SERVICE_NAME}
  namespace: pitflow
  labels:
    app.kubernetes.io/name: pitflow-${SERVICE_NAME}
    app.kubernetes.io/instance: pitflow-${SERVICE_NAME}
    app.kubernetes.io/component: ${COMPONENT}
    app.kubernetes.io/part-of: pitflow
    app.kubernetes.io/managed-by: github-actions
spec:
  selector:
    app.kubernetes.io/name: pitflow-${SERVICE_NAME}
    app.kubernetes.io/instance: pitflow-${SERVICE_NAME}
  ports:
    - name: http
      protocol: TCP
      port: 80
      targetPort: http
  type: ClusterIP
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: pitflow-${SERVICE_NAME}
  namespace: pitflow
  labels:
    app.kubernetes.io/name: pitflow-${SERVICE_NAME}
    app.kubernetes.io/instance: pitflow-${SERVICE_NAME}
    app.kubernetes.io/component: ${COMPONENT}
    app.kubernetes.io/part-of: pitflow
    app.kubernetes.io/managed-by: github-actions
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: pitflow-${SERVICE_NAME}
  minReplicas: 1
  maxReplicas: 3
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: pitflow-${SERVICE_NAME}
  namespace: pitflow
  labels:
    app.kubernetes.io/name: pitflow-${SERVICE_NAME}
    app.kubernetes.io/instance: pitflow-${SERVICE_NAME}
    app.kubernetes.io/component: ${COMPONENT}
    app.kubernetes.io/part-of: pitflow
    app.kubernetes.io/managed-by: github-actions
  annotations:
    alb.ingress.kubernetes.io/group.name: pitflow
    alb.ingress.kubernetes.io/group.order: "${GROUP_ORDER}"
    alb.ingress.kubernetes.io/healthcheck-path: /actuator/health
    alb.ingress.kubernetes.io/target-type: ip
spec:
  ingressClassName: alb
  rules:
    - http:
        paths:
          - path: ${ROUTE_PATH}
            pathType: Prefix
            backend:
              service:
                name: pitflow-${SERVICE_NAME}
                port:
                  name: http
