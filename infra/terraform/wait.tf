resource "null_resource" "wait_for_eks" {
  depends_on = [
    aws_eks_cluster.pitflow_cluster,
    aws_eks_node_group.pitflow_nodes,
    aws_eks_access_policy_association.deployer
  ]

  provisioner "local-exec" {
    command = <<EOT
aws eks wait cluster-active --name ${var.eks_cluster_name} --region us-east-1
EOT
  }
}
