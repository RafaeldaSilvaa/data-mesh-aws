#!/bin/bash
# Script para inicializar o backend do Terraform

set -e

ACCOUNT_TYPE=$1
ACCOUNT_NAME=$2

if [ -z "$ACCOUNT_TYPE" ] || [ -z "$ACCOUNT_NAME" ]; then
  echo "Uso: $0 <account-type> <account-name>"
  echo "Exemplo: $0 central main"
  exit 1
fi

cat > backend.tf << EOF
terraform {
  backend "s3" {
    bucket         = "data-mesh-terraform-state"
    key            = "data-mesh/${ACCOUNT_TYPE}-${ACCOUNT_NAME}/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock-table"
    encrypt        = true
  }
}
EOF

echo "Backend configurado para ${ACCOUNT_TYPE}-${ACCOUNT_NAME}"