# =============================================================================
# Backend remoto · S3 com lock nativo
# =============================================================================
# O bloco está vazio de propósito. Os valores entram na hora do init, por
# ambiente, e o nome do bucket nunca é versionado no Git:
#
#   terraform init \
#     -backend-config=envs/dev/backend.hcl \
#     -backend-config="bucket=meu-bucket-de-estado"
#
# Por que não tem DynamoDB aqui
# -----------------------------
# O tutorial clássico cria uma tabela DynamoDB só para o lock. Isso ficou no
# passado: desde o Terraform 1.10 o backend S3 faz lock nativo com conditional
# writes, e no 1.11 o use_lockfile virou estável. A HashiCorp DEPRECOU o
# dynamodb_table. Resultado: um recurso a menos para manter e zero custo.
#
# O que o bucket precisa ter
# --------------------------
#   versionamento  para voltar no tempo se um apply gravar estado ruim
#   criptografia   o estado guarda segredo em texto claro
#   acesso restrito    quem lê o estado, lê os segredos
# =============================================================================

terraform {
  backend "s3" {
    # Preenchido via -backend-config (envs/<ambiente>/backend.hcl)
  }
}
