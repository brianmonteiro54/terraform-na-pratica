# =============================================================================
# Módulo servidor_web · uma instância servindo uma página
# =============================================================================
# Módulo é função: entrada (variables.tf), corpo (este arquivo) e saída
# (outputs.tf). Três regras que este módulo segue e que valem para os seus:
#
#   1. não declara provider nem backend. Isso é do ambiente que o chama
#   2. não consulta a conta: recebe vpc_id, subnet_id e ami_id prontos
#   3. uma responsabilidade. Se começar a fazer duas coisas, são dois módulos
# =============================================================================

# -----------------------------------------------------------------------------
# Grupo de segurança
# -----------------------------------------------------------------------------
# create_before_destroy existe por um motivo prático: o grupo não pode ser
# apagado enquanto a instância usa ele. Sem isso, qualquer mudança que force
# grupo novo trava no meio do apply.
# -----------------------------------------------------------------------------
resource "aws_security_group" "este" {
  name        = "${var.prefixo_de_nome}-web"
  description = "Grupo da instancia web, gerenciado pelo Terraform"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.prefixo_de_nome}-web"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------------------------------------------------------
# Regras de entrada · uma por chave do mapa
# -----------------------------------------------------------------------------
# Aqui está, em código de verdade, a diferença que a live mostrou na animação.
#
# Com for_each, o endereço de cada regra no estado é o NOME dela:
#
#   aws_vpc_security_group_ingress_rule.entrada["http"]
#   aws_vpc_security_group_ingress_rule.entrada["ssh"]
#
# Remover "ssh" do mapa remove exatamente aquela regra. Se isto fosse uma
# lista com count, remover o item do meio reindexaria todo o resto, e regras
# que ninguém tocou seriam destruídas e recriadas.
#
# Repare também que são recursos de regra separados, não blocos ingress dentro
# do grupo. É a forma atual do provider AWS: cada regra tem id próprio, e uma
# mudança em uma não reescreve as outras.
# -----------------------------------------------------------------------------
# Abrir só a porta 80 tem um efeito colateral que confunde: navegador moderno
# tenta HTTPS antes, a 443 não está aberta, e a tentativa expira. Use curl, ou
# digite o http:// explicitamente. TLS pertence a um load balancer, não aqui.
resource "aws_vpc_security_group_ingress_rule" "entrada" {
  for_each = var.regras_de_entrada

  security_group_id = aws_security_group.este.id
  description       = each.value.descricao
  cidr_ipv4         = each.value.cidr
  from_port         = each.value.porta
  to_port           = each.value.porta
  ip_protocol       = "tcp"

  tags = {
    Name = "${var.prefixo_de_nome}-${each.key}"
  }
}

resource "aws_vpc_security_group_egress_rule" "saida" {
  security_group_id = aws_security_group.este.id
  description       = "Saida liberada, para o dnf instalar o nginx"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = {
    Name = "${var.prefixo_de_nome}-saida"
  }
}

# -----------------------------------------------------------------------------
# A instância
# -----------------------------------------------------------------------------
resource "aws_instance" "este" {
  ami           = var.ami_id
  instance_type = var.tipo_instancia
  subnet_id     = var.subnet_id

  vpc_security_group_ids      = [aws_security_group.este.id]
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/user_data.sh", {
    titulo = var.titulo_da_pagina
  })

  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = {
    Name = "${var.prefixo_de_nome}-web"
  }

  # -------------------------------------------------------------------------
  # Sobre prevent_destroy
  # -------------------------------------------------------------------------
  # O checklist da live manda ligar prevent_destroy no que é irrecuperável:
  # banco de dados, bucket de estado. Uma instância web descartável não é o
  # caso, então aqui fica desligado.
  #
  # E uma limitação que surpreende muita gente: lifecycle NÃO aceita variável.
  # Isto não compila:
  #
  #   lifecycle { prevent_destroy = var.proteger }   # erro
  #
  # O bloco é avaliado antes de os valores existirem. Se precisar de proteção
  # só em produção, o caminho é o próprio diretório de ambiente: envs/prod
  # com o valor literal, ou um módulo com a trava escrita dentro.
  # -------------------------------------------------------------------------
}
