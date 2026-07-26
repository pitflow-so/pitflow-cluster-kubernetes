locals {
  platform_values = jsondecode(data.aws_secretsmanager_secret_version.pitflow.secret_string)

  datadog_api_key = local.platform_values.DATADOG_API_KEY
  load_balancer_url = trimsuffix(
    trimspace(lookup(local.platform_values, "LB_URL", "")),
    "/"
  )
  has_load_balancer_url = (
    local.load_balancer_url != "" &&
    local.load_balancer_url != "http://pending-first-deploy" &&
    can(regex("^https?://[A-Za-z0-9.-]+(?::[0-9]+)?$", local.load_balancer_url))
  )
}
