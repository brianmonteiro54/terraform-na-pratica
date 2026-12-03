# =============================================================================
# Variáveis globais · Exemplo 02
# =============================================================================
# O valor de cada uma vem de envs/<ambiente>/terraform.tfvars. A precedência,
# da mais forte para a mais fraca:
#
#   -var          na linha de comando
#   -var-file     o arquivo que a pipeline passa
#   TF_VAR_x      variável de ambiente
#   default       o que está escrito aqui
# =============================================================================

variable "regiao" {
  description = "Região da AWS"
  type        = string
  default     = "us-east-1"
}

variable "projeto" {
  description = "Nome do projeto, usado no prefixo dos recursos e nas tags"
  type        = string
  default     = "live-terraform"
}

variable "ambiente" {
  description = "Ambiente deste estado: dev ou prod"
  type        = string

  validation {
    # Um ambiente inválido falha no plan, em dois segundos, de graça.
    condition     = contains(["dev", "prod"], var.ambiente)
    error_message = "Ambiente precisa ser dev ou prod."
  }
}

variable "centro_de_custo" {
  description = "Centro de custo para rateio na fatura"
  type        = string
  default     = "postech-soat"
}

variable "owner" {
  description = "Responsável pelos recursos deste ambiente"
  type        = string
  default     = "aluno-postech"
}

variable "tipo_instancia" {
  description = "Tipo da instância EC2 deste ambiente"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro", "t3.small"], var.tipo_instancia)
    error_message = "No AWS Academy use t2.micro, t3.micro ou t3.small."
  }
}

variable "vpc_cidr" {
  description = "Faixa de IP da VPC deste ambiente"
  type        = string
  default     = "10.42.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "Informe um CIDR válido, por exemplo 10.42.0.0/16."
  }
}

variable "zonas" {
  description = "Quantas zonas de disponibilidade usar para as subnets"
  type        = number
  default     = 2

  validation {
    condition     = var.zonas >= 1 && var.zonas <= 3
    error_message = "Use de 1 a 3 zonas."
  }
}

variable "regras_de_entrada" {
  description = <<-TEXTO
    Regras de entrada do grupo de segurança, indexadas por nome.
    A chave é o endereço do recurso no estado: mudar a chave recria a regra,
    mudar o valor altera no lugar. Exemplo para liberar o seu SSH:

      regras_de_entrada = {
        http = { porta = 80, cidr = "0.0.0.0/0",     descricao = "HTTP publico" }
        ssh  = { porta = 22, cidr = "203.0.113.4/32", descricao = "SSH do meu IP" }
      }
  TEXTO

  type = map(object({
    porta     = number
    cidr      = string
    descricao = string
  }))

  default = {
    http = {
      porta     = 80
      cidr      = "0.0.0.0/0"
      descricao = "HTTP publico"
    }
  }
}
