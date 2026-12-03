# =============================================================================
# Providers · quem fala com a nuvem, e como
# =============================================================================
# Aqui mora a configuração do provider: região, credencial e tags padrão. As
# versões ficam em versions.tf, separadas de propósito.
#
# Por que o mercado separa os dois
# --------------------------------
# Isto muda por ambiente: dev e prod podem estar em regiões ou contas
# diferentes. Já a versão do provider é a mesma em todos os ambientes, e muda
# por decisão de atualização. Misturar as duas coisas num arquivo só deixa o
# diff confuso na revisão.
#
# Credencial não aparece em lugar nenhum deste código: o provider lê do
# ambiente, de ~/.aws/credentials ou das variáveis AWS_*. Credencial em
# arquivo .tf é o erro mais caro desta lista.
# =============================================================================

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
