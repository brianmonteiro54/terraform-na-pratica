# =============================================================================
# Locals · apelidos para o que se repete
# =============================================================================
# local não é parâmetro: não recebe valor de fora. É só um nome para uma
# expressão que apareceria em dez lugares. Se você precisa receber valor,
# a ferramenta certa é variable.
# =============================================================================

locals {
  # Prefixo previsível para todo nome de recurso: live-terraform-dev,
  # live-terraform-prod. Nome previsível é o que torna o recurso localizável
  # no console quando alguém precisa achar aquilo às duas da manhã.
  prefixo_de_nome = "${lower(var.projeto)}-${var.ambiente}"

  # Tags aplicadas automaticamente em tudo pelo default_tags do provider.
  tags_comuns = {
    Projeto       = var.projeto
    Ambiente      = var.ambiente
    CentroDeCusto = var.centro_de_custo
    Owner         = var.owner
    ManagedBy     = "Terraform"
    LiveTerraform = "postech-soat"
  }
}
