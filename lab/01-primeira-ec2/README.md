# Exemplo 01 · a primeira EC2

O menor projeto Terraform que ainda ensina algo de verdade: uma rede e uma
instância EC2 servindo uma página, criadas sem ninguém clicar em nada.

Nada aqui usa a VPC default da conta. A rede é criada por este código, do zero,
e destruída junto no fim. São sete recursos, e é justamente isso que torna o
plano interessante de ler.

**Estado local, de propósito.** Você vai abrir o `terraform.tfstate` e ver o
que tem dentro. O exemplo 02 mostra como fica com estado remoto.

---

## Os arquivos

| arquivo | o que tem | padrão |
|---|---|---|
| `main.tf` | a consulta da AMI, o grupo de segurança e a instância | oficial |
| `variables.tf` | a entrada: região, nome, CIDR, tipo da instância | oficial |
| `outputs.tf` | a saída: id, IP, URL e o comando de teste | oficial |
| `versions.tf` | `required_version` e `required_providers` | hábito |
| `providers.tf` | região, credencial e as tags automáticas | hábito |
| `rede.tf` | VPC, internet gateway, subnet, tabela de rotas e associação | hábito |
| `user_data.sh` | o script que instala o nginx no primeiro boot | nenhum |

**Nenhum desses nomes é obrigatório.** O Terraform lê **todos** os `.tf` do
diretório e junta, em qualquer ordem. A separação existe para gente.

O que é padrão de verdade são só os três primeiros: `main.tf`, `variables.tf` e
`outputs.tf`, mais `README` e `LICENSE`, definidos no
[Standard Module Structure](https://developer.hashicorp.com/terraform/language/modules/develop/structure)
da HashiCorp. É o que o Registry indexa e o `terraform-docs` lê. O resto é
convenção de mercado, e vale seguir: separar `versions.tf` faz a atualização de
provider aparecer sozinha no diff do pull request.

---

## Rodando

```bash
terraform init                   # baixa o provider, grava o .terraform.lock.hcl
terraform plan -out=tfplan       # calcula a diferença e SALVA o plano
terraform apply tfplan           # aplica exatamente o que você leu

# espere cerca de um minuto de boot e confirme
curl -s "$(terraform output -raw url)" | head -5
```

**Por que `curl` e não o navegador.** Este laboratório serve HTTP na porta 80 e
não tem TLS. Navegador moderno tenta HTTPS primeiro; a porta 443 não está
aberta no grupo de segurança, então a tentativa expira e aparece
`ERR_CONNECTION_TIMED_OUT` mesmo com a instância no ar. Para ver a página no
navegador, digite o `http://` na barra de endereço, ou use uma janela anônima.

TLS pertence a um load balancer com certificado do ACM, não a uma instância de
laboratório.

Sete recursos sobem:

| recurso | para que serve |
|---|---|
| `aws_vpc.lab` | a rede privada, com a sua faixa de IP |
| `aws_internet_gateway.lab` | a porta para fora. Sem ele a VPC é uma ilha |
| `aws_subnet.publica` | um pedaço da faixa, dentro de uma zona |
| `aws_route_table.publica` | a regra "tudo que não é local sai pelo gateway" |
| `aws_route_table_association.publica` | liga a regra à subnet |
| `aws_security_group.web` | quem pode falar com a máquina, e em qual porta |
| `aws_instance.web` | a máquina |

As duas consultas (`data`) não criam nada, só leem: a AMI mais recente do
Amazon Linux 2023 e a lista de zonas da região.

---

## Os cinco exercícios

### 1. Ler o plano antes de aplicar

A última linha do plano resume tudo:

```
Plan: 7 to add, 0 to change, 0 to destroy.
```

Procure também:

- `+ id = (known after apply)` · valor que só a AWS sabe, depois de criar
- `+ ami = "ami-0abc..."` · a consulta `data.aws_ami` já resolveu, antes de criar nada
- `+ cidr_block = "10.42.0.0/24"` · a função `cidrsubnet` calculou a subnet a
  partir da faixa da VPC, e o valor já aparece no plano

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
  `vpc_security_group_ids = [aws_security_group.web.id]`. A rede inteira está
  em outro arquivo e nem isso importa: o Terraform lê todos os `.tf` e monta
  um grafo só.
- **O grafo deste exemplo é o do slide 9.** VPC primeiro, porque não depende de
  ninguém. Depois o que referencia a VPC. A instância é a última, porque
  depende de subnet e grupo de segurança. No `destroy`, o caminho é o inverso.
- **O único `depends_on` do projeto.** A instância não referencia a tabela de
  rotas, então o Terraform não sabe que precisa dela antes. Sem essa linha, a
  máquina pode subir antes de a rota existir e o `dnf` falha por falta de
  internet. É o caso em que `depends_on` se justifica: dependência real que a
  referência não revela.
- **`validation` nas variáveis.** Digite `tipo_instancia = "m5.24xlarge"` e o
  plan falha na hora, de graça, em vez de o apply morrer no meio depois de a
  Academy recusar a instância.
- **IMDSv2 obrigatório e disco cifrado.** Duas linhas que não custam nada e
  que todo scanner de segurança vai cobrar de você.
