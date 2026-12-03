# =============================================================================
# Saída do módulo servidor_web
# =============================================================================
# Só exponha o que faz sentido para quem chama. Output é contrato: depois que
# alguém depende dele, mudar o nome é mudança que quebra.
# =============================================================================

output "id_da_instancia" {
  description = "Id da instância criada"
  value       = aws_instance.este.id
}

output "ip_publico" {
  description = "IP público da instância"
  value       = aws_instance.este.public_ip
}

output "url" {
  description = "Endereço da página. HTTP, porta 80: a instância não serve TLS"
  value       = "http://${aws_instance.este.public_ip}"
}

output "como_testar" {
  description = "Comando que confirma o servidor no ar sem depender do navegador"
  value       = "curl -s http://${aws_instance.este.public_ip} | head -5"
}

output "id_do_grupo_de_seguranca" {
  description = "Id do grupo de segurança, para quem precisar referenciar"
  value       = aws_security_group.este.id
}

output "regras_criadas" {
  description = "Nomes das regras de entrada que existem neste grupo"
  value       = keys(aws_vpc_security_group_ingress_rule.entrada)
}
