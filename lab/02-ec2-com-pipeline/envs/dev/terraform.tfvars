# =============================================================================
# Ambiente DEV
# =============================================================================
# Este arquivo PODE ser versionado: não tem segredo nenhum aqui. Segredo vai
# em variável de ambiente, em cofre ou em secret da pipeline. Nunca em tfvars.
# =============================================================================

ambiente        = "dev"
regiao          = "us-east-1"
projeto         = "live-terraform"
centro_de_custo = "postech-soat"
owner           = "aluno-postech"

# A instância mais barata que a Academy permite.
# Rede: a faixa do dev
vpc_cidr = "10.42.0.0/16"
zonas    = 2

tipo_instancia = "t3.micro"

# -----------------------------------------------------------------------------
# Portas liberadas
# -----------------------------------------------------------------------------
# Para liberar o seu SSH, descomente o bloco ssh e troque pelo seu IP:
#
#   curl -s https://checkip.amazonaws.com
#
# Depois rode o plan e repare: a regra http existente não é tocada. Só nasce
# a regra ssh. É o for_each trabalhando: a chave é o nome, não a posição.
# -----------------------------------------------------------------------------
regras_de_entrada = {
  http = {
    porta     = 80
    cidr      = "0.0.0.0/0"
    descricao = "HTTP publico"
  }

  # ssh = {
  #   porta     = 22
  #   cidr      = "SEU.IP.AQUI/32"
  #   descricao = "SSH do meu IP"
  # }
}
