resource "aws_eks_cluster" "pitflow_cluster" {
  name     = var.eks_cluster_name
  role_arn = data.aws_iam_role.eks_cluster_role.arn
  version  = var.eks_kubernetes_version

  access_config {
    authentication_mode = "API_AND_CONFIG_MAP"
  }

  vpc_config {
    subnet_ids = data.aws_subnets.default.ids
  }
}

resource "aws_launch_template" "pitflow_nodes" {
  name_prefix = "${var.eks_node_group_name}-"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${var.project_name}-eks-node"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_eks_node_group" "pitflow_nodes" {
  cluster_name    = aws_eks_cluster.pitflow_cluster.name
  node_group_name = var.eks_node_group_name
  node_role_arn   = data.aws_iam_role.eks_node_role.arn
  version         = var.eks_kubernetes_version
  ami_type        = var.eks_node_ami_type

  subnet_ids = data.aws_subnets.default.ids

  launch_template {
    id      = aws_launch_template.pitflow_nodes.id
    version = aws_launch_template.pitflow_nodes.latest_version
  }

  scaling_config {
    desired_size = 1
    max_size     = 3
    min_size     = 1
  }

  tags = {
    "k8s.io/cluster-autoscaler/enabled"     = "true"
    "k8s.io/cluster-autoscaler/pitflow-eks" = "owned"
  }

  instance_types = ["t3.medium"]
  capacity_type  = "ON_DEMAND"

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}

resource "aws_eks_access_entry" "cluster_admin" {
  cluster_name  = aws_eks_cluster.pitflow_cluster.name
  principal_arn = var.eks_admin_principal_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "cluster_admin" {
  cluster_name  = aws_eks_cluster.pitflow_cluster.name
  principal_arn = aws_eks_access_entry.cluster_admin.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

resource "aws_eks_access_entry" "deployer" {
  cluster_name  = aws_eks_cluster.pitflow_cluster.name
  principal_arn = data.aws_iam_role.eks_deployer_role.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "deployer" {
  cluster_name  = aws_eks_cluster.pitflow_cluster.name
  principal_arn = aws_eks_access_entry.deployer.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

output "eks_cluster_name" {
  value = aws_eks_cluster.pitflow_cluster.name
}
