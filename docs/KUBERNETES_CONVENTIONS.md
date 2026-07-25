# Convenções Kubernetes do PitFlow

Estas convenções devem ser aplicadas a todos os serviços de negócio antes da
publicação no EKS.

## Namespace

Todos os serviços de negócio utilizam o namespace `pitflow`. O namespace é
criado pelo Terraform do repositório `pitflow-cluster-kubernetes`; aplicações
não devem criá-lo.

## Nomes dos recursos

Para um serviço chamado `<service>`, usar:

```text
Deployment: pitflow-<service>
Service:    pitflow-<service>
HPA:        pitflow-<service>
Ingress:    pitflow-<service>
ConfigMap:  pitflow-<service>-config
Secret:     pitflow-<service>-secrets
```

## Labels obrigatórias

```yaml
app.kubernetes.io/name: pitflow-<service>
app.kubernetes.io/instance: pitflow-<service>
app.kubernetes.io/component: <bounded-context>
app.kubernetes.io/part-of: pitflow
app.kubernetes.io/managed-by: github-actions
```

O `Deployment.spec.selector.matchLabels` e o `Service.spec.selector` devem usar
somente `name` e `instance`. As mesmas duas labels devem existir no template do
pod.

## Imagens

Todos os serviços usam o ECR compartilhado indicado por `ECR_URL`:

```text
<service>-<commit-sha>
```

Deployments nunca devem usar `latest`.

## Entrada HTTP

Cada serviço publica um `Service` `ClusterIP` e seu próprio `Ingress`. Todos os
Ingress usam:

```yaml
alb.ingress.kubernetes.io/group.name: pitflow
alb.ingress.kubernetes.io/target-type: ip
```

Faixas de `group.order`:

```text
1-99     rotas específicas dos microserviços
100-899  aplicações e rotas intermediárias
900      catch-all temporário do monólito
1000     fallback da plataforma
```

## Configuração

- Configurações não sensíveis ficam no `ConfigMap` do serviço.
- Senhas, tokens e chaves ficam no `Secret` do serviço.
- Enquanto a migração para Parameter Store não ocorrer, a fonte dos dois tipos
  de valor continua sendo `pitflow/bootstrap` no Secrets Manager.
- O pipeline materializa apenas as chaves consumidas pelo próprio serviço.

## Recursos mínimos

Cada serviço deve possuir:

- `Deployment`;
- `Service` `ClusterIP`;
- `ConfigMap`;
- `Secret`;
- `HorizontalPodAutoscaler`;
- `Ingress`;
- startup, readiness e liveness probes;
- requests e limits de CPU e memória.
