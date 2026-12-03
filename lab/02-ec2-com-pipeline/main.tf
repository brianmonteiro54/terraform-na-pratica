# =============================================================================
# Módulo raiz · Exemplo 02
# =============================================================================
# Compare este arquivo com o main.tf do exemplo 01. Lá existiam recursos; aqui
# existe uma chamada de módulo e nada mais. O módulo raiz é declarativo: ele
# diz O QUE o ambiente tem, e cada módulo filho sabe COMO construir.
#
# Esta é a mesma forma dos projetos de verdade: o main.tf da fase 5 tem sete
# chamadas de módulo e nenhum recurso solto.
#
# E as chamadas de módulo ficam TODAS aqui, mesmo quando os recursos estão
# espalhados em outros arquivos. Isso não é gosto: é o que a documentação da
# HashiCorp pede no Standard Module Structure, e é o que faz este arquivo
# responder sozinho a pergunta "o que existe neste ambiente?".
# =============================================================================

# -----------------------------------------------------------------------------
# 1 · Rede
# -----------------------------------------------------------------------------
module "rede" {
  # checkov:skip=CKV_AWS_130:subnet pública com IP público é o objetivo aqui
  # checkov:skip=CKV2_AWS_11:VPC Flow Logs ficam fora do laboratório
  source = "github.com/brianmonteiro54/terraform-aws-vpc-network//modules/vpc?ref=c54c9bc1c6075d9ae9b939bc83187b1934d658f5"

  # --- Identificação ---
  name        = "${local.prefixo_de_nome}-vpc"
  environment = var.ambiente
  vpc_cidr    = var.vpc_cidr

  # --- Dimensionamento ---
  # Duas zonas bastam para o laboratório. O módulo fatia o CIDR da VPC em
  # pedaços de subnet_newbits bits: com /16 e 8 bits, saem subnets /24.
  max_availability_zones = var.zonas
  subnet_newbits         = 8

  # --- Só subnet pública ---
  # Subnet privada sem NAT é um beco sem saída: a instância não alcançaria o
  # repositório para instalar o nginx. E NAT gateway custa por hora, mesmo
  # parado. Nada neste laboratório precisa de um, então fica desligado.
  enable_public_subnets   = true
  enable_private_subnets  = false
  enable_nat_gateway      = false
  map_public_ip_on_launch = true

  # --- DNS ---
  # Sem resolução de nome, nada que roda dentro da instância funciona.
  enable_dns_hostnames = true
  enable_dns_support   = true
}

# -----------------------------------------------------------------------------
# 2 · O servidor
# -----------------------------------------------------------------------------
module "servidor_web" {
  source = "./modules/servidor_web"

  # --- Identificação ---
  prefixo_de_nome = local.prefixo_de_nome
  ambiente        = var.ambiente

  # --- Rede, criada pelo módulo de rede. A imagem vem de data.tf ---
  vpc_id    = module.rede.vpc_id
  subnet_id = module.rede.public_subnet_ids[0]
  ami_id    = data.aws_ami.al2023.id

  # --- Dimensionamento, diferente por ambiente (ver envs/<ambiente>) ---
  tipo_instancia = var.tipo_instancia

  # --- Portas liberadas, por nome ---
  # A chave do mapa é o endereço do recurso. Acrescentar "ssh" aqui não mexe
  # na regra "http" que já existe: é o for_each da live, resolvendo na prática.
  regras_de_entrada = var.regras_de_entrada

  titulo_da_pagina = "${var.projeto} · ${var.ambiente}"
}
