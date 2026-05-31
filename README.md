# Cost Guardrails 101 (AWS Fundamentals Workshop)

Terraform-first workshop for new cloud engineers using two environments:
- `sandbox`
- `production`

## Folder Layout

- `DEMO.md` - instructor-led class flow
- `terraform/` - shared Terraform stack
- `terraform/environments/sandbox/` - sandbox deployment entrypoint + tfvars
- `terraform/environments/production/` - production deployment entrypoint + tfvars
- `scripts/10_audit_tags.sh` - tag audit visualization script

## Prereqs

- Terraform >= 1.5
- AWS CLI v2
- `jq`
- AWS permissions for EC2, EBS, S3, SNS, Budgets

## Configure Env Vars

Create and edit these before deploy:
- `terraform/environments/sandbox/terraform.tfvars`
- `terraform/environments/production/terraform.tfvars`

## Deploy Sandbox

```bash
cd terraform/environments/sandbox
terraform init
terraform apply -auto-approve
bash ../../scripts/10_audit_tags.sh sandbox
```

## Deploy Production

```bash
cd terraform/environments/production
terraform init
terraform apply -auto-approve
bash ../../scripts/10_audit_tags.sh production
```

## Teardown

```bash
cd terraform/environments/production
terraform destroy -auto-approve

cd terraform/environments/sandbox
terraform destroy -auto-approve
```
