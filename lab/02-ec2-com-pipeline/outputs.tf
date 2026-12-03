# =============================================================================
# Outputs · Exemplo 02
# =============================================================================
# O módulo raiz repassa o que o módulo filho devolveu. Quem consome este estado
# não precisa saber que existe um módulo chamado servidor_web.
# =============================================================================

output "url" {
  description = "Endereço da página servida pela instância"
  value       = module.servidor_web.url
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
