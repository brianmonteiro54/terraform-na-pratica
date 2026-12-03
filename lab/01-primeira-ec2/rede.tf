# =============================================================================
# A rede · VPC, gateway, subnet e rota
# =============================================================================
# Cinco recursos para uma máquina ter internet. Vale entender o porquê de cada
# um, porque é a base de qualquer coisa que você suba na AWS depois:
#
#   aws_vpc                      a rede privada, com a sua própria faixa de IP
#   aws_internet_gateway         a porta para fora. Sem ele, a VPC é uma ilha
#   aws_subnet                   um pedaço da faixa, dentro de uma zona
#   aws_route_table + route      a regra "tudo que não é local, vai pelo gateway"
#   aws_route_table_association  conecta a regra à subnet
#
# Esta é também a melhor ilustração do grafo de dependências: olhe as
# referências entre os blocos e repare que a ordem do apply se desenha sozinha.
#
#   vpc → gateway → tabela de rotas → rota
#    └──→ subnet  ──────────────────→ associação → instância
#
# Ninguém escreveu essa ordem em lugar nenhum. Ela nasce das referências.
# =============================================================================

# As zonas de disponibilidade da região. Usamos a primeira para a subnet.
# Filtramos as opt-in porque elas exigem habilitação na conta e cobram mais.
data "aws_availability_zones" "disponiveis" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# -----------------------------------------------------------------------------
# A VPC
# -----------------------------------------------------------------------------
# checkov:skip=CKV2_AWS_11:VPC Flow Logs ficam fora do laboratório
# -----------------------------------------------------------------------------
resource "aws_vpc" "lab" {
  cidr_block = var.vpc_cidr

  # Sem estas duas, a instância não resolve nome nenhum e o dnf falha.
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = var.nome
  }
}

# -----------------------------------------------------------------------------
# A porta para fora
# -----------------------------------------------------------------------------
resource "aws_internet_gateway" "lab" {
  vpc_id = aws_vpc.lab.id

  tags = {
    Name = var.nome
  }
}

# -----------------------------------------------------------------------------
# A subnet pública
# -----------------------------------------------------------------------------
# cidrsubnet(10.42.0.0/16, 8, 0) devolve 10.42.0.0/24: a função fatia a faixa
# da VPC em pedaços de 256 endereços e pega o primeiro. Escrever o CIDR na mão
# funciona, mas na hora de ter cinco subnets a conta começa a errar.
#
# map_public_ip_on_launch é o que faz a instância nascer com IP público.
# Sem isso, ela sobe sem endereço e ninguém alcança a página.
# -----------------------------------------------------------------------------
resource "aws_subnet" "publica" {
  vpc_id                  = aws_vpc.lab.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, 0)
  availability_zone       = data.aws_availability_zones.disponiveis.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.nome}-publica"
  }
}

# -----------------------------------------------------------------------------
# A rota para fora
# -----------------------------------------------------------------------------
# A rota local (dentro da VPC) a AWS cria sozinha. O que falta declarar é o
# resto do mundo: 0.0.0.0/0 sai pelo internet gateway.
# -----------------------------------------------------------------------------
resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }

  tags = {
    Name = "${var.nome}-publica"
  }
}

# Tabela de rotas não vale nada solta: precisa estar associada a uma subnet.
resource "aws_route_table_association" "publica" {
  subnet_id      = aws_subnet.publica.id
  route_table_id = aws_route_table.publica.id
}
