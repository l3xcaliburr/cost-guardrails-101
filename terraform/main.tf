data "aws_caller_identity" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  account_id  = data.aws_caller_identity.current.account_id
  bucket_name = lower("${var.name_prefix}-${local.account_id}-${var.aws_region}")

  # Keep Name for demo readability, merge optional governance tags from var.resource_tags.
  instance_tags = merge({ Name = "${var.name_prefix}-ec2" }, var.resource_tags)
  volume_tags   = merge({ Name = "${var.name_prefix}-orphan-ebs" }, var.resource_tags)
  bucket_tags   = merge({ Name = "${var.name_prefix}-bucket" }, var.resource_tags)
}

resource "aws_instance" "demo" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = local.instance_tags
}

resource "aws_ebs_volume" "orphan" {
  availability_zone = data.aws_availability_zones.available.names[0]
  size              = 20
  type              = "gp3"

  tags = local.volume_tags
}

resource "aws_s3_bucket" "demo" {
  bucket = local.bucket_name

  tags = local.bucket_tags
}

resource "aws_s3_object" "seed_logs" {
  bucket  = aws_s3_bucket.demo.id
  key     = "logs/today.txt"
  content = "hello class"
}

resource "aws_s3_object" "seed_artifact" {
  bucket  = aws_s3_bucket.demo.id
  key     = "artifacts/build-001.txt"
  content = "build artifact"
}

resource "aws_s3_bucket_lifecycle_configuration" "demo" {
  bucket = aws_s3_bucket.demo.id

  rule {
    id     = "expire-logs"
    status = "Enabled"

    filter {
      prefix = "logs/"
    }

    expiration {
      days = 7
    }
  }
}

resource "aws_sns_topic" "budget_alerts" {
  count = var.create_budget_stack ? 1 : 0
  name  = "${var.name_prefix}-budget-alerts"

  tags = var.resource_tags
}

resource "aws_sns_topic_policy" "budget_publish" {
  count = var.create_budget_stack ? 1 : 0
  arn   = aws_sns_topic.budget_alerts[0].arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowBudgetsPublish"
        Effect = "Allow"
        Principal = {
          Service = "budgets.amazonaws.com"
        }
        Action   = "sns:Publish"
        Resource = aws_sns_topic.budget_alerts[0].arn
      }
    ]
  })
}

resource "aws_sns_topic_subscription" "email" {
  count     = var.create_budget_stack ? 1 : 0
  topic_arn = aws_sns_topic.budget_alerts[0].arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_budgets_budget" "monthly" {
  count        = var.create_budget_stack ? 1 : 0
  name         = "${var.name_prefix}-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.budget_limit_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 50
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alerts[0].arn]
  }

  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 80
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alerts[0].arn]
  }
}
