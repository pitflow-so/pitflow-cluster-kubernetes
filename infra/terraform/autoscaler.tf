resource "helm_release" "cluster_autoscaler" {
  provider = helm.eks

  name       = "cluster-autoscaler"
  namespace  = "kube-system"
  repository = "https://kubernetes.github.io/autoscaler"
  chart      = "cluster-autoscaler"
  version    = "9.59.0"

  values = [
    yamlencode({
      cloudProvider = "aws"
      autoDiscovery = {
        clusterName = aws_eks_cluster.pitflow_cluster.name
      }
      awsRegion = var.aws_region
      image = {
        repository = "registry.k8s.io/autoscaling/cluster-autoscaler"
        tag        = "v1.36.1"
      }
      rbac = {
        create = true
      }
      fullnameOverride = "cluster-autoscaler-pitflow"
      extraArgs = {
        balance-similar-node-groups = true
        scale-down-unneeded-time    = "5m"
        v                           = 4
      }
    })
  ]

  depends_on = [
    null_resource.wait_for_eks,
    aws_eks_node_group.pitflow_nodes
  ]

  wait            = true
  timeout         = 600
  atomic          = true
  cleanup_on_fail = true
}
