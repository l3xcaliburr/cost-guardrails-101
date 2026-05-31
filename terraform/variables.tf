variable "aws_region" {
  description = "AWS region for demo resources"
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "cost-demo"
}

variable "ami_id" {
  description = "AMI ID for demo EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for bad-state spend demo"
  type        = string
  default     = "t3.large"
}

variable "resource_tags" {
  description = "Tags to apply to all resources. Use empty map for untagged scenario."
  type        = map(string)
  default     = {}
}

variable "create_budget_stack" {
  description = "Whether to create budget + SNS alert stack"
  type        = bool
  default     = false
}

variable "alert_email" {
  description = "Email for budget notifications (required when create_budget_stack=true)"
  type        = string
  default     = ""

  validation {
    condition     = var.create_budget_stack ? length(trimspace(var.alert_email)) > 0 : true
    error_message = "alert_email must be set when create_budget_stack is true."
  }
}

variable "budget_limit_usd" {
  description = "Monthly budget limit in USD"
  type        = number
  default     = 20
}
