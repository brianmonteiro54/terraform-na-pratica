# =============================================================================
# TFLint · o que o plan não pega
# =============================================================================
# terraform validate confere sintaxe e referência. O tflint confere convenção
# e erro de operação: variável sem tipo, output sem descrição, módulo sem
# versão fixa, tipo de instância que não existe na região.
#
# Instalação:
#   brew install tflint
#   ou https://github.com/terraform-linters/tflint/releases
#
# Uso:
#   tflint --init && tflint --recursive
# =============================================================================

config {
  # Só inspeciona módulos locais (./modules/...). Módulo remoto exigiria init.
  call_module_type = "local"
  force            = false
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.45.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

# -----------------------------------------------------------------------------
# Boas práticas de Terraform
# -----------------------------------------------------------------------------
rule "terraform_required_version" {
  enabled = true
}

rule "terraform_required_providers" {
  enabled = true
}

rule "terraform_documented_variables" {
  enabled = true
}

rule "terraform_documented_outputs" {
  enabled = true
}

rule "terraform_typed_variables" {
  enabled = true
}

rule "terraform_unused_declarations" {
  enabled = true
}

rule "terraform_naming_convention" {
  enabled = true

  variable {
    format = "snake_case"
  }

  output {
    format = "snake_case"
  }

  resource {
    format = "snake_case"
  }

  module {
    format = "snake_case"
  }

  data {
    format = "snake_case"
  }

  locals {
    format = "snake_case"
  }
}

rule "terraform_deprecated_interpolation" {
  enabled = true
}

rule "terraform_module_pinned_source" {
  enabled = true
}

rule "terraform_standard_module_structure" {
  enabled = true
}
