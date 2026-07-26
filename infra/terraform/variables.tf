variable "aws_region" {
  description = "Região AWS usada pelos recursos da plataforma."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nome do projeto usado nos recursos compartilhados."
  type        = string
  default     = "pitflow"
}

variable "eks_cluster_name" {
  description = "Nome do cluster EKS"
  type        = string
  default     = "pitflow-eks"
}

variable "eks_cluster_role_name" {
  description = "Role IAM exclusiva usada pelo control plane do EKS."
  type        = string
  default     = "LabEksClusterRole"
}

variable "eks_node_role_name" {
  description = "Role IAM exclusiva usada pelas instancias do node group."
  type        = string
  default     = "LabEksNodeRole"
}

variable "eks_deployer_role_name" {
  description = "Role IAM usada pelo Terraform local e pela pipeline para administrar recursos internos do EKS."
  type        = string
  default     = "LabRole"
}

variable "eks_admin_principal_arn" {
  description = "Principal IAM autorizado a administrar o cluster pelo console e pela API de acesso do EKS."
  type        = string
  default     = "arn:aws:iam::388799375729:user/rafael-admin"
}

variable "eks_kubernetes_version" {
  description = "Versao minor do Kubernetes usada pelo control plane e node group do EKS."
  type        = string
  default     = "1.35"
}

variable "eks_node_group_name" {
  description = "Nome do grupo de nós EKS"
  type        = string
  default     = "pitflow-node-group"
}

variable "eks_node_ami_type" {
  description = "Tipo de AMI usado pelo node group gerenciado."
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "ecr_repository_name" {
  description = "Nome do repositório ECR compartilhado pelos microserviços"
  type        = string
  default     = "pitflow-services"
}

variable "secret_name" {
  description = "Secrets Manager secret read by the Lambda functions."
  type        = string
  default     = "pitflow/bootstrap"
}

variable "auth_lambda_name" {
  description = "Nome da função Lambda de autenticação."
  type        = string
  default     = "pitflow-auth"
}

variable "budget_form_lambda_name" {
  description = "Nome da função Lambda de formulário de orçamento."
  type        = string
  default     = "pitflow-budget-form"
}
