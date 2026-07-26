resource "helm_release" "metrics_server" {
  provider = helm.eks

  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  version    = "3.13.1"

  namespace = "kube-system"

  values = [
    yamlencode({
      containerPort = 10251
      hostNetwork = {
        enabled = true
      }
      args = [
        "--secure-port=10251",
        "--kubelet-insecure-tls"
      ]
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
