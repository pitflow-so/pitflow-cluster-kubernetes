data "aws_iam_role" "eks_cluster_role" {
  name = var.eks_cluster_role_name
}

data "aws_iam_role" "eks_node_role" {
  name = var.eks_node_role_name
}

data "aws_iam_role" "eks_deployer_role" {
  name = var.eks_deployer_role_name
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  # Houve um erro então estou excluindo us-east-1e
  filter {
    name   = "availabilityZone"
    values = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d", "us-east-1f"]
  }
}

data "aws_eks_cluster" "cluster" {
  name = aws_eks_cluster.pitflow_cluster.name
}

data "aws_eks_cluster_auth" "cluster" {
  name = aws_eks_cluster.pitflow_cluster.name
}


data "aws_secretsmanager_secret" "pitflow" {
  name = var.secret_name
}

data "aws_secretsmanager_secret_version" "pitflow" {
  secret_id = data.aws_secretsmanager_secret.pitflow.id
}

data "aws_lambda_function" "auth" {
  function_name = var.auth_lambda_name
}

data "aws_lambda_function" "budget_form" {
  function_name = var.budget_form_lambda_name
}
