# =============================================================================
# Outputs · o contrato de saída
# =============================================================================
# Output é o que este diretório expõe para fora: para você, para o terminal e
# para outro estado que queira consumir este.
# =============================================================================

output "id_da_instancia" {
  description = "Id da instância na AWS, o mesmo que fica guardado no estado"
  value       = aws_instance.web.id
}

output "ip_publico" {
  description = "IP público da instância"
  value       = aws_instance.web.public_ip
}

output "url" {
  description = "Endereço para abrir no navegador depois de um minuto de boot"
  value       = "http://${aws_instance.web.public_ip}"
}

output "ami_usada" {
  description = "Id da AMI resolvida pela consulta, para você conferir qual imagem subiu"
  value       = data.aws_ami.al2023.id
}
