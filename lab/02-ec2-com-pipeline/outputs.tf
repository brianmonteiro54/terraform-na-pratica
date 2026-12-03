# =============================================================================
# Outputs · Exemplo 02
# =============================================================================
# O módulo raiz repassa o que o módulo filho devolveu. Quem consome este estado
# não precisa saber que existe um módulo chamado servidor_web.
# =============================================================================

output "url" {
  description = "Endereço da página. HTTP, porta 80: a instância não serve TLS"
  value       = module.servidor_web.url
}

output "como_testar" {
  description = "Comando que confirma o servidor no ar sem depender do navegador"
  value       = module.servidor_web.como_testar
}

output "ip_publico" {
  description = "IP público da instância"
  value       = module.servidor_web.ip_publico
}

output "id_da_instancia" {
  description = "Id da instância na AWS"
  value       = module.servidor_web.id_da_instancia
}

output "conta_aws" {
  description = "Conta em que este estado aplicou, para conferir antes de confirmar"
  value       = data.aws_caller_identity.atual.account_id
}

output "vpc_id" {
  description = "Id da VPC criada pelo módulo de rede"
  value       = module.rede.vpc_id
}

output "subnets_publicas" {
  description = "Ids das subnets públicas, uma por zona de disponibilidade"
  value       = module.rede.public_subnet_ids
}
