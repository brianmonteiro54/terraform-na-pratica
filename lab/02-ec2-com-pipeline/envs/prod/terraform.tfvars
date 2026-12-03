# =============================================================================
# Ambiente PROD
# =============================================================================
# Mesmo código do dev, valores diferentes. É assim que um projeto cresce sem
# duplicar HCL: o que muda entre ambientes é dado, não código.
#
# Diferenças deste ambiente:
#   instância um tamanho acima
#   porta 80 continua pública porque é um servidor web, mas o SSH nunca é
# =============================================================================

ambiente        = "prod"
regiao          = "us-east-1"
projeto         = "live-terraform"
centro_de_custo = "postech-soat"
owner           = "aluno-postech"

# Rede: faixa diferente do dev, para um dia os dois conversarem sem colidir
vpc_cidr = "10.52.0.0/16"
zonas    = 2

tipo_instancia = "t3.small"

regras_de_entrada = {
  http = {
    porta     = 80
    cidr      = "0.0.0.0/0"
    descricao = "HTTP publico"
  }
}
