# =============================================================================
# Backend · ambiente PROD
# =============================================================================
# Mesmo código, outra chave, outro estado. Nada de branch por ambiente: branch
# de ambiente envelhece mal, acumula divergência e ninguém sabe mais o que está
# onde. Ambiente é diretório.
#
# Em projeto de verdade, prod ainda ganha BUCKET e CONTA separados, com
# credencial própria. Aqui ficou o mesmo bucket para o laboratório rodar numa
# conta só do AWS Academy.
# =============================================================================

key          = "live-terraform/prod/terraform.tfstate"
region       = "us-east-1"
encrypt      = true
use_lockfile = true
