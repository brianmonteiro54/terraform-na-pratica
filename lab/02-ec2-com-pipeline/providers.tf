# =============================================================================
# Providers · Exemplo 02
# =============================================================================
# Igual ao exemplo 01, com uma diferença importante: as tags obrigatórias agora
# vêm de local.tags_comuns, calculado a partir das variáveis do ambiente. Assim
# dev e prod se identificam sozinhos, sem ninguém repetir tag em recurso algum.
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

  default_tags {
    tags = local.tags_comuns
  }
}
