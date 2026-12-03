# =============================================================================
# Backend · ambiente DEV
# =============================================================================
# O nome do bucket NÃO está aqui de propósito: ele entra no init como segundo
# -backend-config, vindo de variável de ambiente local ou de secret na pipeline.
# Assim o mesmo código serve para a sua conta e para a conta de quem clonar.
#
#   terraform init \
#     -backend-config=envs/dev/backend.hcl \
#     -backend-config="bucket=$TF_BACKEND_BUCKET"
#
# A chave (key) é o que separa os estados. Um estado por ambiente é o que
# define o seu raio de dano: um apply errado no dev não alcança o prod.
# =============================================================================

key          = "live-terraform/dev/terraform.tfstate"
region       = "us-east-1"
encrypt      = true
use_lockfile = true
