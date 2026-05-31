terraform {
  required_version = ">= 1.5.0"
}

module "cost_guardrails" {
  source = "../.."

  aws_region          = var.aws_region
  name_prefix         = var.name_prefix
  ami_id              = var.ami_id
  instance_type       = var.instance_type
  create_budget_stack = var.create_budget_stack
  alert_email         = var.alert_email
  budget_limit_usd    = var.budget_limit_usd
  resource_tags       = var.resource_tags
}

output "instance_id" {
  value = module.cost_guardrails.instance_id
}

output "volume_id" {
  value = module.cost_guardrails.volume_id
}

output "bucket_name" {
  value = module.cost_guardrails.bucket_name
}

output "budget_name" {
  value = module.cost_guardrails.budget_name
}

output "aws_region" {
  value = module.cost_guardrails.aws_region
}
