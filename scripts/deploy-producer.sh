#!/bin/bash
# Script para implantar uma conta produtora

set -e

ACCOUNT_ID=$1
PROFILE_NAME=$2

if [ -z "$ACCOUNT_ID" ] || [ -z "$PROFILE_NAME" ]; then
  echo "Uso: $0 <account-id> <profile-name>"
  echo "Exemplo: $0 123456789012 producer-account"
  exit 1
fi

cd examples/multi-account/producer

# Configurar variáveis
cat > terraform.tfvars << EOF
central_account_id = "$(cd ../central && terraform output central_account_id)"
central_producer_role_arn = "$(cd ../central && terraform output producer_role_arn)"
kms_key_arn = "$(cd ../central && terraform output kms_key_arn)"
EOF

# Inicializar backend se não existir
if [ ! -f backend.tf ]; then
  ../../scripts/init-backend.sh producer $ACCOUNT_ID
fi

# Inicializar Terraform
terraform init

# Aplicar configuração
AWS_PROFILE=$PROFILE_NAME terraform apply -auto-approve

echo "Implantação da conta produtora $ACCOUNT_ID concluída!"