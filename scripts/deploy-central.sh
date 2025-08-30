#!/bin/bash
# Script para implantar a conta central

set -e

cd examples/multi-account/central

# Inicializar backend se não existir
if [ ! -f backend.tf ]; then
  ../../scripts/init-backend.sh central main
fi

# Inicializar Terraform
terraform init

# Aplicar configuração
terraform apply -auto-approve

echo "Implantação da conta central concluída!"