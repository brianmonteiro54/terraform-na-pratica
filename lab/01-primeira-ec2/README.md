# Exemplo 01 · a primeira EC2

O menor projeto Terraform que ainda ensina algo de verdade: uma instância EC2
servindo uma página, criada sem ninguém clicar em nada.

**Estado local, de propósito.** Você vai abrir o `terraform.tfstate` e ver o
que tem dentro. O exemplo 02 mostra como fica com estado remoto.

---

## Os arquivos

| arquivo | o que tem |
|---|---|
| `providers.tf` | versão do Terraform, versão do provider e as tags automáticas |
| `main.tf` | as consultas, o grupo de segurança e a instância |
| `variables.tf` | a entrada: região, nome, tipo da instância |
| `outputs.tf` | a saída: id, IP e a URL para abrir no navegador |
| `user_data.sh` | o script que instala o nginx no primeiro boot |

Nenhum arquivo é obrigatório com esses nomes. O Terraform lê **todos** os
`.tf` do diretório e junta. A separação existe para gente, não para a
ferramenta.

---

## Rodando

```bash
terraform init                   # baixa o provider, grava o .terraform.lock.hcl
terraform plan -out=tfplan       # calcula a diferença e SALVA o plano
terraform apply tfplan           # aplica exatamente o que você leu

terraform output url             # espere ~1 min de boot e abra no navegador
```

Quatro recursos sobem: o grupo de segurança, duas regras dentro dele e a
instância. As três consultas (`data`) não criam nada, só leem.

---

## Os cinco exercícios

### 1. Ler o plano antes de aplicar

A última linha do plano resume tudo:

```
Plan: 4 to add, 0 to change, 0 to destroy.
```

Procure também:

- `+ id = (known after apply)` · valor que só a AWS sabe, depois de criar
- `+ ami = "ami-0abc..."` · a consulta `data.aws_ami` já resolveu, antes de criar nada

### 2. Abrir o estado

```bash
terraform state list
terraform state show aws_instance.web | head -40
```

O que o estado guarda é o **endereço do mundo real**: o `id` da instância.
Sem isso, o Terraform não teria como saber que ela existe, e tentaria criar
tudo de novo no próximo apply.

Abra o `terraform.tfstate` num editor. É JSON. Repare que não existe nada
cifrado ali dentro: se este projeto tivesse uma senha, ela estaria legível.
Por isso o arquivo é tratado como credencial, nunca vai para o Git e, quando
remoto, mora em bucket cifrado e restrito.

### 3. Provocar um drift

Drift é o mundo real discordando do estado. Quase sempre nasce de um clique no
console. Vamos simular pelo terminal:

```bash
aws ec2 create-tags \
  --resources "$(terraform output -raw id_da_instancia)" \
  --tags Key=Name,Value=mexi-no-console

terraform plan
```

O plano acusa `~ update in-place` e quer **desfazer a sua mão**, porque o
código continua dizendo outra coisa. Duas saídas:

- `terraform apply` e o Terraform devolve o nome correto
- ou você conserta o código, se a mudança no console era a certa

O que não existe é terceira opção: ou está no código, ou vai ser desfeito.

### 4. Ver um `-/+` de verdade

Abra o `user_data.sh` e mude qualquer linha da página. Depois:

```bash
terraform plan
```

```
# aws_instance.web must be replaced
-/+ resource "aws_instance" "web" {
      ~ user_data = "..." -> "..." # forces replacement
```

Como `user_data_replace_on_change = true`, script novo exige máquina nova.
Numa instância descartável isso é certo. Num banco de dados, a mesma linha
destrói os dados: é daí que vem o aviso da live de ler sempre a palavra
**forces replacement**.

### 5. Destruir

```bash
terraform destroy
```

Repare na ordem: a instância sai primeiro, o grupo de segurança depois. É o
grafo de dependências ao contrário. Ninguém é destruído antes de quem depende
dele.

---

## Coisas que valem reparar no código

- **Nenhum id fixo.** A AMI vem de uma consulta, a VPC vem da default, a
  subnet vem da lista. Fixar id é o caminho mais curto para um projeto que só
  funciona na sua conta.
- **A ordem no arquivo não significa nada.** O grupo de segurança está escrito
  antes da instância, mas o que define a ordem é a referência
  `vpc_security_group_ids = [aws_security_group.web.id]`.
- **`validation` nas variáveis.** Digite `tipo_instancia = "m5.24xlarge"` e o
  plan falha na hora, de graça, em vez de o apply morrer no meio depois de a
  Academy recusar a instância.
- **IMDSv2 obrigatório e disco cifrado.** Duas linhas que não custam nada e
  que todo scanner de segurança vai cobrar de você.
