# =============================================================================
# Exemplo 02 · atalhos para o ciclo
# =============================================================================
# O Makefile existe para ninguém errar o -var-file nem o -backend-config na
# pressa. Todo comando exige ENV, e todo apply usa o plano salvo.
#
#   make init ENV=dev
#   make plan ENV=dev
#   make apply ENV=dev
#   make destroy ENV=dev
#
# Antes de qualquer coisa, exporte o bucket do estado:
#   export TF_BACKEND_BUCKET=meu-bucket-de-estado
# =============================================================================

ENV ?= dev

CYAN   := \033[0;36m
GREEN  := \033[0;32m
YELLOW := \033[1;33m
RED    := \033[0;31m
NC     := \033[0m

.DEFAULT_GOAL := help

.PHONY: help
help: ## Mostra esta ajuda
	@printf "$(CYAN)Terraform na Prática · exemplo 02$(NC)\n"
	@printf "$(YELLOW)Uso:$(NC) make <comando> ENV=dev|prod\n\n"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-14s$(NC) %s\n", $$1, $$2}'

# -----------------------------------------------------------------------------
# Guardas
# -----------------------------------------------------------------------------
.PHONY: check-env
check-env:
	@if [ ! -d "envs/$(ENV)" ]; then \
		printf "$(RED)ambiente '$(ENV)' não existe (envs/$(ENV)/)$(NC)\n"; exit 1; fi

.PHONY: check-bucket
check-bucket:
	@if [ -z "$$TF_BACKEND_BUCKET" ]; then \
		printf "$(RED)defina TF_BACKEND_BUCKET com o nome do bucket do estado$(NC)\n"; \
		printf "  export TF_BACKEND_BUCKET=meu-bucket-de-estado\n"; exit 1; fi

# -----------------------------------------------------------------------------
# Ciclo
# -----------------------------------------------------------------------------
.PHONY: init
init: check-env check-bucket ## Configura o backend e baixa os providers
	@printf "$(CYAN)→ init · $(ENV)$(NC)\n"
	terraform init \
		-backend-config=envs/$(ENV)/backend.hcl \
		-backend-config="bucket=$$TF_BACKEND_BUCKET" \
		-reconfigure

.PHONY: plan
plan: check-env ## Calcula o que vai mudar e salva o plano em tfplan.bin
	@printf "$(CYAN)→ plan · $(ENV)$(NC)\n"
	terraform plan \
		-var-file=envs/$(ENV)/terraform.tfvars \
		-out=tfplan.bin

.PHONY: apply
apply: check-env ## Aplica o plano salvo, não recalcula nada
	@if [ ! -f tfplan.bin ]; then \
		printf "$(RED)não existe tfplan.bin. Rode: make plan ENV=$(ENV)$(NC)\n"; exit 1; fi
	@printf "$(CYAN)→ apply do plano revisado · $(ENV)$(NC)\n"
	terraform apply tfplan.bin
	@rm -f tfplan.bin

.PHONY: destroy
destroy: check-env ## Destrói o ambiente (pede confirmação digitada)
	@printf "$(RED)isto destrói tudo em $(ENV)$(NC)\n"
	@read -p "digite '$(ENV)' para confirmar: " c && [ "$$c" = "$(ENV)" ] || \
		(printf "$(YELLOW)abortado$(NC)\n"; exit 1)
	terraform destroy -var-file=envs/$(ENV)/terraform.tfvars

# -----------------------------------------------------------------------------
# Qualidade · o que a pipeline roda antes de deixar passar
# -----------------------------------------------------------------------------
.PHONY: fmt
fmt: ## Formata o código
	terraform fmt -recursive .

.PHONY: fmt-check
fmt-check: ## Confere a formatação sem alterar nada
	@terraform fmt -check -recursive . && printf "$(GREEN)formatação ok$(NC)\n" || \
		(printf "$(RED)código mal formatado. Rode: make fmt$(NC)\n"; exit 1)

.PHONY: validate
validate: ## Valida sintaxe e referências, sem precisar de backend
	terraform init -backend=false -input=false >/dev/null
	terraform validate

.PHONY: lint
lint: ## Roda o tflint, se estiver instalado
	@command -v tflint >/dev/null 2>&1 || \
		{ printf "$(YELLOW)tflint não instalado, pulando$(NC)\n"; exit 0; }
	tflint --recursive

.PHONY: check
check: fmt-check validate ## O mínimo que o CI exige

# -----------------------------------------------------------------------------
# Inspeção do estado
# -----------------------------------------------------------------------------
.PHONY: state-list
state-list: ## Lista o que o estado conhece
	terraform state list

.PHONY: output
output: ## Mostra os outputs do estado atual
	terraform output

.PHONY: clean
clean: ## Remove arquivos locais, sem tocar no estado remoto
	rm -rf .terraform tfplan.bin
	@printf "$(GREEN)limpo$(NC)\n"
