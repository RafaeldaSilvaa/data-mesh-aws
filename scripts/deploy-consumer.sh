#!/bin/bash
# Script para implantar uma conta consumidora

set -e

ACCOUNT_ID=$1
PROFILE_NAME=$2

if [ -z "$ACCOUNT_ID" ] || [ -z "$PROFILE_NAME" ]; then
  echo "Uso: $0 <account-id> <profile-name>"
  echo "Exemplo: $0 123456789012 consumer-account"
  exit 1
fi

cd examples/multi-account/consumer

# Configurar variáveis
cat > terraform.tfvars << EOF
central_account_id = "$(cd ../central && terraform output central_account_id)"
central_consumer_role_arn = "$(cd ../central && terraform output consumer_role_arn)"
EOF

# Inicializar backend se não existir
if [ ! -f backend.tf ]; then
  ../../scripts/init-backend.sh consumer $ACCOUNT_ID
fi

# Inicializar Terraform
terraform init

# Aplicar configuração
AWS_PROFILE=$PROFILE_NAME terraform apply -auto-approve

echo "Implantação da conta consumidora $ACCOUNT_ID concluída!"