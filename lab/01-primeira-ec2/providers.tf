# =============================================================================
# Providers · versões fixas e tags automáticas
# =============================================================================
# Duas decisões que aparecem na live e valem para qualquer projeto:
#
#   required_version  trava a versão do Terraform. Sem isso, cada máquina roda
#                     uma versão diferente e o plano muda sem o código mudar.
#   version "~> 6.0"  permite 6.1, 6.2 ... e proíbe o salto para a 7.0, que é
#                     onde moram as mudanças que quebram.
#
# Repare que NÃO existe bloco backend aqui: este exemplo usa estado local, de
# propósito, para você abrir o arquivo terraform.tfstate e ver o que tem dentro.
# O exemplo 02 mostra como fica com estado remoto.
# =============================================================================

terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.regiao

  # default_tags aplica estas tags em TODO recurso criado por este provider.
  # Economiza repetição e garante que nada nasça sem dono identificado.
  default_tags {
    tags = {
      Projeto   = "live-terraform"
      Ambiente  = "lab"
      Owner     = var.owner
      ManagedBy = "Terraform"
    }
  }
}
