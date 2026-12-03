# =============================================================================
# Versões · o que este projeto exige para rodar
# =============================================================================
# Separado de providers.tf por convenção de mercado, não por exigência da
# ferramenta. O motivo é prático: este é o arquivo que o time abre antes de
# atualizar provider, e a mudança aqui precisa ser visível na revisão.
#
# O backend fica em backend.tf, também separado, por um motivo parecido:
# mudar onde o estado mora é das mudanças mais sensíveis que existem.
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
