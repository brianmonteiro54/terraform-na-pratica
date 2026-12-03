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
  description = "Endereço da página. HTTP, porta 80: o laboratório não tem TLS"
  value       = "http://${aws_instance.web.public_ip}"
}

output "como_testar" {
  description = "Comando que confirma o servidor no ar sem depender do navegador"
  value       = "curl -s http://${aws_instance.web.public_ip} | head -5"
}

output "ami_usada" {
  description = "Id da AMI resolvida pela consulta, para você conferir qual imagem subiu"
  value       = data.aws_ami.al2023.id
}

output "vpc_id" {
  description = "Id da VPC criada por este laboratório"
  value       = aws_vpc.lab.id
}

output "subnet_publica_cidr" {
  description = "Faixa da subnet pública, calculada por cidrsubnet"
  value       = aws_subnet.publica.cidr_block
}
