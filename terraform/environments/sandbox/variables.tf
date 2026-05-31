variable "aws_region" {
  type        = string
  description = "AWS region"
}

variable "name_prefix" {
  type        = string
  description = "Name prefix for resources"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for EC2 instance"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
}

variable "create_budget_stack" {
  type        = bool
  description = "Create budget and SNS resources"
}

variable "alert_email" {
  type        = string
  description = "Budget alert subscription email"
}

variable "budget_limit_usd" {
  type        = number
  description = "Monthly budget in USD"
}

variable "resource_tags" {
  type        = map(string)
  description = "Resource tags"
}
