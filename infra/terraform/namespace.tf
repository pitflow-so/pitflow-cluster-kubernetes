resource "kubernetes_namespace_v1" "pitflow" {
  metadata {
    name = "pitflow"

    labels = {
      "app.kubernetes.io/name"       = "pitflow"
      "app.kubernetes.io/part-of"    = "pitflow"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  depends_on = [null_resource.wait_for_eks]
}
