# =============================================================================
# Entrada do módulo servidor_web
# =============================================================================
# Este arquivo é o contrato de entrada: é o que alguém precisa ler para usar
# o módulo sem abrir o main.tf. Por isso toda variável tem type e description.
# =============================================================================

variable "prefixo_de_nome" {
  description = "Prefixo aplicado ao nome de todos os recursos do módulo"
  type        = string
}

variable "ambiente" {
  description = "Ambiente ao qual estes recursos pertencem: dev ou prod"
  type        = string
}

variable "vpc_id" {
  description = "Id da VPC onde o grupo de segurança é criado"
  type        = string
}

variable "subnet_id" {
  description = "Id da subnet onde a instância sobe"
  type        = string
}

variable "ami_id" {
  description = "Id da AMI usada pela instância, resolvido pelo módulo raiz"
  type        = string
}

variable "tipo_instancia" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.micro"
}

variable "regras_de_entrada" {
  description = "Regras de entrada do grupo de segurança, indexadas por nome"

  type = map(object({
    porta     = number
    cidr      = string
    descricao = string
  }))

  default = {}
}

variable "titulo_da_pagina" {
  description = "Texto exibido na página servida pela instância"
  type        = string
  default     = "Terraform na Prática"
}
