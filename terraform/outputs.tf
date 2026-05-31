output "instance_id" {
  value = aws_instance.demo.id
}

output "volume_id" {
  value = aws_ebs_volume.orphan.id
}

output "bucket_name" {
  value = aws_s3_bucket.demo.id
}

output "budget_name" {
  value = try(aws_budgets_budget.monthly[0].name, null)
}

output "aws_region" {
  value = var.aws_region
}
