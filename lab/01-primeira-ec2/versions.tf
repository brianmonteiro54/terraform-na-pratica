# =============================================================================
# Versões · o que este projeto exige para rodar
# =============================================================================
# Arquivo separado por convenção, não por exigência: o Terraform lê todos os
# .tf do diretório e junta. A separação existe por um motivo de operação: este
# é o arquivo que o time abre antes de atualizar provider, e num pull request
# a mudança aqui salta aos olhos.
#
# Duas decisões que aparecem na live e valem para qualquer projeto:
#
#   required_version  trava a versão do Terraform. Sem isso, cada máquina roda
#                     uma versão diferente e o plano muda sem o código mudar.
#   version "~> 6.0"  permite 6.1, 6.2 ... e proíbe o salto para a 7.0, que é
#                     onde moram as mudanças que quebram.
#
# Repare que NÃO existe bloco backend aqui: este exemplo usa estado local, de
# propósito, para você abrir o arquivo terraform.tfstate e ver o que tem dentro.
# O exemplo 02 mostra como fica com estado remoto, em backend.tf.
# =============================================================================

terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
