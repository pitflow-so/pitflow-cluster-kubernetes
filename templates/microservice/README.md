# Template de microserviço

O arquivo `workload.yaml.tpl` é uma referência para novos serviços. Ele contém
Deployment, Service ClusterIP, HPA e Ingress.

Variáveis esperadas:

```text
SERVICE_NAME
COMPONENT
CONTAINER_IMAGE
IMAGE_VERSION
CPU_REQUEST
MEMORY_REQUEST
CPU_LIMIT
MEMORY_LIMIT
ROUTE_PATH
GROUP_ORDER
```

Exemplo de renderização:

```bash
export SERVICE_NAME=inventory
export COMPONENT=inventory
export CONTAINER_IMAGE=example.dkr.ecr.us-east-1.amazonaws.com/pitflow-services:inventory-sha
export IMAGE_VERSION=inventory-sha
export CPU_REQUEST=200m
export MEMORY_REQUEST=384Mi
export CPU_LIMIT=600m
export MEMORY_LIMIT=768Mi
export ROUTE_PATH=/inventory
export GROUP_ORDER=20

envsubst < workload.yaml.tpl > workload.yaml
```

ConfigMap e Secret permanecem específicos de cada serviço, pois suas chaves
dependem do bounded context.
