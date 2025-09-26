#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "Uso: $0 <aws-region> <bucket-name> <dynamo-table-name>"
  exit 1
fi

REGION=$1
BUCKET=$2
TABLE=$3

aws s3api create-bucket --bucket "$BUCKET" --create-bucket-configuration LocationConstraint="$REGION" --region "$REGION" || true
aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled --region "$REGION"
aws s3api put-bucket-encryption --bucket "$BUCKET" --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}' --region "$REGION"

aws dynamodb create-table \
  --table-name "$TABLE" \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region "$REGION" || true

echo "Backend creado. Configura backend.hcl con:"
cat <<EOF
bucket  = "$BUCKET"
key     = "global/terraform.tfstate"
region  = "$REGION"
dynamodb_table = "$TABLE"
encrypt = true
EOF
