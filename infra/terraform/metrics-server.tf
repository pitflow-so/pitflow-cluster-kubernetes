resource "aws_eks_addon" "metrics_server" {
  cluster_name                = aws_eks_cluster.pitflow_cluster.name
  addon_name                  = "metrics-server"
  addon_version               = "v0.9.0-eksbuild.2"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  depends_on = [
    null_resource.wait_for_eks,
    aws_eks_node_group.pitflow_nodes
  ]
}
