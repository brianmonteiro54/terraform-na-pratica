# =============================================================================
# Providers · quem fala com a nuvem, e como
# =============================================================================
# Região, credencial e tags padrão. As versões ficam em versions.tf.
#
# A diferença em relação ao exemplo 01: as tags obrigatórias agora vêm de
# local.tags_comuns, calculado a partir das variáveis do ambiente. Assim dev e
# prod se identificam sozinhos, sem ninguém repetir tag em recurso algum.
#
# Credencial não aparece neste código. O provider lê do ambiente, e na pipeline
# vem dos secrets do repositório.
# =============================================================================

provider "aws" {
  region = var.regiao

  default_tags {
    tags = local.tags_comuns
  }
}
