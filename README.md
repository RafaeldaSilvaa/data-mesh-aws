# Data Mesh Architecture on AWS

Implementação completa de uma arquitetura Data Mesh na AWS usando Terraform, com suporte para implantação em conta única ou múltiplas contas.

## Características

- **Separação de responsabilidades**: SOR, SOT e SPEC
- **Governança centralizada**: Lake Formation para controle de acesso
- **Múltiplas contas**: Suporte para implantação em várias contas AWS
- **Segurança**: Criptografia KMS e políticas IAM de menor privilégio
- **Automação**: Scripts bash para implantação simplificada
- **Ingestão de dados**: Kinesis Firehose para ingestão em tempo real

## Conceitos Implementados

- **SOR (System of Record)**: Dados brutos nas contas produtoras
- **SOT (Single Source of Truth)**: Dados processados na conta central
- **SPEC (Single Purpose of Excellence)**: Dados enriquecidos para casos de uso específicos

## Pré-requisitos

- Terraform 1.0+
- AWS CLI configurada
- Múltiplas contas AWS (para implantação multi-conta)
- Permissões adequadas para criar recursos AWS

## Implantação Rápida

### Single Account
```bash
cd examples/single-account
cp terraform.tfvars.example terraform.tfvars
# Edite terraform.tfvars com suas configurações
terraform init
terraform plan
terraform apply