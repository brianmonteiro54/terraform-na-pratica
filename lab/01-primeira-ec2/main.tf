# =============================================================================
# Exemplo 01 · uma EC2 servindo uma página, e nada mais
# =============================================================================
# O objetivo aqui não é a infraestrutura: é o ciclo.
#
#   terraform init    baixa o provider e grava o .terraform.lock.hcl
#   terraform plan    compara código, estado e realidade
#   terraform apply   executa na ordem do grafo e atualiza o estado
#
# São quatro recursos de verdade (um deles é o grupo de segurança) e três
# consultas. Tudo roda na VPC default da conta, para você não precisar criar
# rede nenhuma antes de começar.
# =============================================================================

# -----------------------------------------------------------------------------
# Consultas · o que o Terraform LÊ, mas não cria
# -----------------------------------------------------------------------------
# data source é leitura. Nada aqui aparece como "+ create" no plano.
# -----------------------------------------------------------------------------

# A AMI mais recente do Amazon Linux 2023. Perceba que não fixamos um id:
# o id muda a cada atualização da imagem, e fixar um deixa a conta presa a
# uma imagem velha. Em produção, o caminho do meio é fixar a AMI por versão.
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# A VPC default da conta. Toda conta nova tem uma, e usar ela aqui evita
# criar rede só para subir uma máquina de laboratório.
data "aws_vpc" "default" {
  default = true
}

# As subnets dessa VPC. Pegamos a primeira na hora de criar a instância.
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# -----------------------------------------------------------------------------
# Grupo de segurança · quem pode falar com a máquina
# -----------------------------------------------------------------------------
# checkov:skip=CKV_AWS_260:porta 80 aberta é o objetivo deste laboratório
# -----------------------------------------------------------------------------
resource "aws_security_group" "web" {
  name        = "${var.nome}-web"
  description = "Libera HTTP de entrada e tudo de saida"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP de qualquer lugar, para a aula"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Saida liberada, para o dnf instalar o nginx"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.nome}-web"
  }
}

# -----------------------------------------------------------------------------
# A instância
# -----------------------------------------------------------------------------
# Repare nas referências: subnet_id, vpc_security_group_ids e ami apontam para
# outros blocos. É isso, e só isso, que monta o grafo de dependências. A ordem
# em que os blocos aparecem neste arquivo não significa nada.
# -----------------------------------------------------------------------------
resource "aws_instance" "web" {
  ami           = data.aws_ami.al2023.id
  instance_type = var.tipo_instancia
  subnet_id     = data.aws_subnets.default.ids[0]

  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  # O script roda uma vez, no primeiro boot.
  user_data = templatefile("${path.module}/user_data.sh", {
    titulo = var.nome
  })

  # Mudar o script acima passa a exigir máquina nova. É o jeito honesto:
  # script novo em máquina antiga não roda, e o Terraform diria que está tudo
  # bem. Com isto ligado, o plano mostra -/+ e você vê a recriação chegando.
  user_data_replace_on_change = true

  # IMDSv2 obrigatório. Sem isso, qualquer processo dentro da máquina lê as
  # credenciais da instância com um GET simples.
  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = {
    Name = var.nome
  }
}
