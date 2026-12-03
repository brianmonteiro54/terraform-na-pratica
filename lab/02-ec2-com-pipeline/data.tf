# =============================================================================
# Consultas · o que este diretório lê da conta
# =============================================================================
# Ficam no módulo raiz e são passadas para os módulos filhos como entrada. O
# módulo não consulta a conta por conta própria: ele recebe ids prontos. Isso
# deixa o módulo testável e impede que ele dependa de como a sua conta é.
# =============================================================================

# A AMI mais recente do Amazon Linux 2023.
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

# A VPC default da conta, para o laboratório não precisar criar rede.
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Quem está rodando o Terraform agora. Útil no output, para você conferir em
# qual conta o apply vai cair antes de confirmar.
data "aws_caller_identity" "atual" {}
