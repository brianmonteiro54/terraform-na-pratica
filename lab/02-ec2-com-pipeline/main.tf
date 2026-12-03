# =============================================================================
# Módulo raiz · Exemplo 02
# =============================================================================
# Compare este arquivo com o main.tf do exemplo 01. Lá existiam recursos; aqui
# existe uma chamada de módulo e nada mais. O módulo raiz é declarativo: ele
# diz O QUE o ambiente tem, e cada módulo filho sabe COMO construir.
#
# Esta é a mesma forma dos projetos de verdade: o main.tf da fase 5 tem sete
# chamadas de módulo e nenhum recurso solto.
# =============================================================================

module "servidor_web" {
  source = "./modules/servidor_web"

  # --- Identificação ---
  prefixo_de_nome = local.prefixo_de_nome
  ambiente        = var.ambiente

  # --- Rede e imagem, resolvidas no módulo raiz (ver data.tf) ---
  vpc_id    = data.aws_vpc.default.id
  subnet_id = data.aws_subnets.default.ids[0]
  ami_id    = data.aws_ami.al2023.id

  # --- Dimensionamento, diferente por ambiente (ver envs/<ambiente>) ---
  tipo_instancia = var.tipo_instancia

  # --- Portas liberadas, por nome ---
  # A chave do mapa é o endereço do recurso. Acrescentar "ssh" aqui não mexe
  # na regra "http" que já existe: é o for_each da live, resolvendo na prática.
  regras_de_entrada = var.regras_de_entrada

  titulo_da_pagina = "${var.projeto} · ${var.ambiente}"
}
