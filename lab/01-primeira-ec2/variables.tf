# =============================================================================
# Variáveis · a entrada deste exemplo
# =============================================================================
# Toda variável tem type e description. Sem descrição, ninguém sabe usar o seu
# código, e o terraform-docs gera documentação vazia.
# =============================================================================

variable "regiao" {
  description = "Região da AWS onde a instância sobe"
  type        = string
  default     = "us-east-1"
}

variable "nome" {
  description = "Nome da instância, usado também no grupo de segurança e na página"
  type        = string
  default     = "live-terraform"

  validation {
    # Falha no plan, antes de a AWS cobrar pelo erro de digitação.
    condition     = can(regex("^[a-z0-9-]+$", var.nome))
    error_message = "Use apenas letras minúsculas, números e hífen."
  }
}

variable "vpc_cidr" {
  description = "Faixa de IP da VPC criada por este laboratório"
  type        = string
  default     = "10.42.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "Informe um CIDR válido, por exemplo 10.42.0.0/16."
  }
}

variable "tipo_instancia" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.micro"

  validation {
    # O AWS Academy só permite instâncias pequenas. Barrar aqui evita um apply
    # que falha no meio, com metade dos recursos criados.
    condition     = contains(["t2.micro", "t3.micro", "t3.small"], var.tipo_instancia)
    error_message = "No AWS Academy use t2.micro, t3.micro ou t3.small."
  }
}

variable "owner" {
  description = "Quem é responsável por este recurso, para a tag Owner"
  type        = string
  default     = "aluno-postech"
}
