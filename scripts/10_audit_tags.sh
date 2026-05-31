#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ENV_NAME="${1:-sandbox}"
TF_DIR="${ROOT_DIR}/terraform/environments/${ENV_NAME}"

if [ ! -d "${TF_DIR}" ]; then
  echo "Environment not found: ${ENV_NAME}"
  echo "Usage: bash scripts/10_audit_tags.sh [sandbox|production]"
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "jq is required for this audit script."
  exit 1
fi

cd "${TF_DIR}"

INSTANCE_ID=$(terraform output -raw instance_id)
VOLUME_ID=$(terraform output -raw volume_id)
BUCKET_NAME=$(terraform output -raw bucket_name)
AWS_REGION=$(terraform output -raw aws_region)

check_tags() {
  local resource_name="$1"
  local tags_json="$2"

  local required=(owner env app ttl)
  local missing=()

  for key in "${required[@]}"; do
    if ! echo "${tags_json}" | jq -e --arg k "${key}" 'has($k)' >/dev/null; then
      missing+=("${key}")
    fi
  done

  if [ "${#missing[@]}" -eq 0 ]; then
    echo "PASS ${resource_name}: has owner/env/app/ttl"
  else
    echo "FAIL ${resource_name}: missing ${missing[*]}"
  fi
}

EC2_TAGS=$(aws ec2 describe-tags \
  --region "${AWS_REGION}" \
  --filters "Name=resource-id,Values=${INSTANCE_ID}" \
  --query 'Tags[].{Key:Key,Value:Value}' --output json | jq 'map({(.Key): .Value}) | add // {}')

EBS_TAGS=$(aws ec2 describe-tags \
  --region "${AWS_REGION}" \
  --filters "Name=resource-id,Values=${VOLUME_ID}" \
  --query 'Tags[].{Key:Key,Value:Value}' --output json | jq 'map({(.Key): .Value}) | add // {}')

S3_TAGS=$(aws s3api get-bucket-tagging --region "${AWS_REGION}" --bucket "${BUCKET_NAME}" --output json 2>/dev/null | jq '.TagSet | map({(.Key): .Value}) | add // {}' || echo '{}')

echo "=== Tag Audit Report ==="
check_tags "EC2 ${INSTANCE_ID}" "${EC2_TAGS}"
check_tags "EBS ${VOLUME_ID}" "${EBS_TAGS}"
check_tags "S3 ${BUCKET_NAME}" "${S3_TAGS}"
