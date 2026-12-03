# Terraform na Prática · laboratório

Laboratório da live **Terraform na Prática** da Pós Tech FIAP (SOAT).

Dois exemplos, na ordem em que a gente aprende de verdade:

| | o que é | o que você aprende |
|---|---|---|
| [`01-primeira-ec2/`](01-primeira-ec2/) | rede e EC2 escritas à mão, estado local | o ciclo `init` · `plan` · `apply`, o grafo de dependências, o estado e o drift |
| [`02-ec2-com-pipeline/`](02-ec2-com-pipeline/) | a mesma coisa com módulos, estado remoto e CI/CD | como um projeto de verdade é organizado, e por que o apply usa um plano salvo |

O segundo exemplo é o primeiro, crescido. Mesma infraestrutura, estrutura de
projeto profissional. Compare os dois `main.tf` lado a lado: é a aula inteira
em dois arquivos.

---

## O que você precisa antes de começar

| ferramenta | versão | por que |
|---|---|---|
| [Terraform](https://developer.hashicorp.com/terraform/install) | `>= 1.11` | o `use_lockfile` do backend S3 ficou estável nessa versão |
| [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) | v2 | para configurar credencial e conferir recurso pelo terminal |
| conta AWS | AWS Academy serve | o laboratório cabe no Free Tier: uma `t3.micro` |

### Credencial do AWS Academy

A sessão da Academy **expira em algumas horas**. Quando expirar, o Terraform
devolve este erro, que assusta e não é nada:

```
Error: ... retrieving caller identity from STS: ... InvalidClientTokenId:
The security token included in the request is invalid
```

Traduzindo: o código está certo, a credencial venceu. Pegue de novo em
**Lab → AWS Details → AWS CLI** e cole no `~/.aws/credentials`:

```ini
[default]
aws_access_key_id     = ASIA...
aws_secret_access_key = ...
aws_session_token     = ...
```

Confira se a sessão está viva antes de qualquer coisa:

```bash
aws sts get-caller-identity
```

> **Nunca** coloque esses três valores em arquivo `.tf` nem em `.tfvars`.
> O `.gitignore` deste repositório protege o descuido, mas a regra vem antes
> da ferramenta.

---

## Exemplo 01 · a primeira EC2

```bash
cd 01-primeira-ec2

terraform init                   # baixa o provider, grava o lock
terraform plan -out=tfplan       # calcula e SALVA o plano
terraform apply tfplan           # aplica exatamente o que você revisou

# espere cerca de um minuto de boot e confirme com curl
curl -s "$(terraform output -raw url)" | head -5
```

A verificação é com `curl` por um motivo prático: o laboratório serve **HTTP na
porta 80** e navegador moderno tenta HTTPS primeiro. Como a porta 443 não está
aberta, a tentativa expira e aparece `ERR_CONNECTION_TIMED_OUT` mesmo com o
servidor no ar. No navegador, digite o `http://` explicitamente.

Cinco coisas para fazer com esse diretório, na ordem:

1. **Leia o plano.** São sete recursos: VPC, internet gateway, subnet, tabela
   de rotas, associação, grupo de segurança e a instância. A última linha
   resume: `Plan: 7 to add, 0 to change, 0 to destroy.` O número que importa
   é sempre o `to destroy`.
2. **Abra o estado.** Depois do apply, apareceu um `terraform.tfstate`.
   É JSON. Procure o `id` da instância: é o endereço do mundo real.
   ```bash
   terraform state list
   terraform state show aws_instance.web | head -30
   ```
3. **Provoque um drift.** Mude a tag pelo console da AWS, ou pelo terminal:
   ```bash
   aws ec2 create-tags --resources "$(terraform output -raw id_da_instancia)" \
     --tags Key=Name,Value=mexi-no-console
   terraform plan      # o Terraform quer desfazer a sua mão
   ```
4. **Veja um `-/+` de verdade.** Mude uma linha do `user_data.sh` e rode o
   plan. Como `user_data_replace_on_change = true`, o plano mostra
   `must be replaced` e `forces replacement`. Essa é a linha que, num banco de
   dados, acabaria com o seu dia.
5. **Destrua.** Laboratório que fica ligado consome crédito:
   ```bash
   terraform destroy
   ```

Detalhes de cada arquivo: [`01-primeira-ec2/README.md`](01-primeira-ec2/README.md).

---

## Exemplo 02 · a mesma EC2, com pipeline

Aqui entram as coisas que um projeto precisa para sobreviver a mais de uma
pessoa: estado remoto com lock, um módulo, um diretório por ambiente e uma
pipeline que planeja no pull request e aplica o plano aprovado.

### 1. Criar o bucket do estado, uma vez

```bash
export TF_BACKEND_BUCKET="live-terraform-state-$(aws sts get-caller-identity --query Account --output text)"

aws s3api create-bucket --bucket "$TF_BACKEND_BUCKET" --region us-east-1

# versionamento: é o seu desfazer quando um apply gravar estado ruim
aws s3api put-bucket-versioning --bucket "$TF_BACKEND_BUCKET" \
  --versioning-configuration Status=Enabled

# criptografia: o estado guarda segredo em texto claro
aws s3api put-bucket-encryption --bucket "$TF_BACKEND_BUCKET" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

# nada de bucket de estado público
aws s3api put-public-access-block --bucket "$TF_BACKEND_BUCKET" \
  --public-access-block-configuration \
  "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

> **Sem DynamoDB.** O tutorial clássico cria uma tabela só para o lock. Desde
> o Terraform 1.10 o backend S3 faz lock nativo, e no 1.11 o `use_lockfile`
> ficou estável. A HashiCorp **deprecou** o `dynamodb_table`. Um recurso a
> menos para manter, e zero custo.

### 2. Rodar

Três diferenças em relação ao exemplo 01, e todas aparecem na linha de comando:
o `init` recebe a configuração do backend, o `plan` recebe o arquivo de
variáveis do ambiente, e o `apply` recebe o plano salvo.

```bash
cd 02-ec2-com-pipeline

# init: duas configurações de backend. A segunda traz o bucket, que não é
# versionado no Git
terraform init \
  -backend-config=envs/dev/backend.hcl \
  -backend-config="bucket=$TF_BACKEND_BUCKET"

# plan: o -var-file escolhe o ambiente, o -out salva o plano
terraform plan -var-file=envs/dev/terraform.tfvars -out=tfplan

# apply: executa o arquivo, sem recalcular nada
terraform apply tfplan

terraform output
```

Para trabalhar no outro ambiente, troque `dev` por `prod` nos três caminhos.
São três trocas, e isso é de propósito: é o atrito que faz você notar em qual
ambiente está antes de apertar enter.

No fim da aula:

```bash
terraform destroy -var-file=envs/dev/terraform.tfvars
```

Detalhes: [`02-ec2-com-pipeline/README.md`](02-ec2-com-pipeline/README.md).

---

## A pipeline

Quatro workflows em [`.github/workflows/`](.github/workflows/):

| workflow | quando roda | o que faz |
|---|---|---|
| `terraform-ci.yml` | pull request | `fmt -check`, `validate` e um `plan` comentado no PR |
| `terraform-cd.yml` | merge em `main`, ou na mão | salva o plano, espera aprovação e aplica **aquele** plano |
| `terraform-drift.yml` | na mão (cron comentado) | `plan -detailed-exitcode` para achar quem mexeu no console |
| `terraform-destroy.yml` | na mão, com confirmação digitada | destrói o ambiente, com o plano de destruição no log |

### Por que o CD tem dois jobs

```
job plano        terraform plan -out=tfplan.bin  →  artefato
                            ↓
                   portão de aprovação (environment do GitHub)
                            ↓
job aplicação    terraform apply tfplan.bin
```

O apply **não recalcula nada**: ele executa o arquivo que foi gerado e
revisado. Sem isso, entre o seu "olhei o plano e está ok" e o apply, o mundo
pode ter mudado, e você aplica algo que ninguém viu.

O Terraform recusa um plano velho: se o estado mudou depois do `plan`, o apply
para e manda planejar de novo. Isso é proteção, não chateação.

### Configurar no seu fork

**Settings → Secrets and variables → Actions → New repository secret**

| secret | valor |
|---|---|
| `AWS_ACCESS_KEY_ID` | da sessão da Academy |
| `AWS_SECRET_ACCESS_KEY` | da sessão da Academy |
| `AWS_SESSION_TOKEN` | da sessão da Academy |
| `TF_BACKEND_BUCKET` | o nome do bucket criado acima |

**Settings → Environments → New environment**, crie `dev` e `prod`. Em
cada um, marque **Required reviewers** e ponha o seu usuário. Pronto: agora
nenhum apply acontece sem alguém clicar em aprovar.

Sem os secrets, o CI continua rodando `fmt` e `validate` e avisa que o plano
foi ignorado. O repositório clonado funciona de cara, mesmo sem conta na AWS.

> **O que ficou de fora, e onde isso existe de verdade.** Projeto maduro ainda
> roda `tflint`, `checkov`, `trivy` e `infracost` no CI, e isso costuma morar
> num workflow central reusável, chamado assim:
> ```yaml
> jobs:
>   ci:
>     uses: minha-org/devops-template/.github/workflows/terraform-ci.yml@v2.1.0
> ```
> Aqui os passos estão escritos à mão, um por um, porque o objetivo é você
> poder ler cada linha. O `tflint` está configurado em
> `02-ec2-com-pipeline/.tflint.hcl` e roda local com `tflint --recursive`.

---

## Onde cada lição da live está no código

| lição | arquivo |
|---|---|
| versões fixas e lock | [`01-primeira-ec2/providers.tf`](01-primeira-ec2/providers.tf) |
| o grafo nasce das referências | [`01-primeira-ec2/rede.tf`](01-primeira-ec2/rede.tf) |
| `depends_on` para o que a referência não revela | [`01-primeira-ec2/main.tf`](01-primeira-ec2/main.tf) |
| módulo externo pinado por commit | [`02-ec2-com-pipeline/main.tf`](02-ec2-com-pipeline/main.tf) |
| estado remoto com `use_lockfile` | [`02-ec2-com-pipeline/backend.tf`](02-ec2-com-pipeline/backend.tf) |
| `variable`, `local` e `output` | [`variables.tf`](02-ec2-com-pipeline/variables.tf) · [`locals.tf`](02-ec2-com-pipeline/locals.tf) · [`outputs.tf`](02-ec2-com-pipeline/outputs.tf) |
| módulo como função | [`modules/servidor_web/`](02-ec2-com-pipeline/modules/servidor_web/) |
| `for_each` por chave, não por posição | [`modules/servidor_web/main.tf`](02-ec2-com-pipeline/modules/servidor_web/main.tf) |
| por que `lifecycle` não aceita variável | [`modules/servidor_web/main.tf`](02-ec2-com-pipeline/modules/servidor_web/main.tf) (fim do arquivo) |
| um diretório é um estado e um raio de dano | [`envs/`](02-ec2-com-pipeline/envs/) |
| plano revisado em pull request | [`.github/workflows/terraform-ci.yml`](.github/workflows/terraform-ci.yml) |
| apply do plano salvo | [`.github/workflows/terraform-cd.yml`](.github/workflows/terraform-cd.yml) |
| drift | [`.github/workflows/terraform-drift.yml`](.github/workflows/terraform-drift.yml) |

---

## Quando der erro

| mensagem | o que é | o que fazer |
|---|---|---|
| `InvalidClientTokenId` | sessão da Academy expirou | pegue a credencial de novo em Lab → AWS Details |
| `NoSuchBucket` no init | o bucket do estado não existe | crie o bucket, ou confira o `TF_BACKEND_BUCKET` |
| `Error acquiring the state lock` | outro apply está rodando, ou um apply morreu no meio | espere; se morreu, `terraform force-unlock <id>` |
| `UnauthorizedOperation` | a Academy não permite aquela ação | use `t3.micro`/`t3.small`, sem IAM nem VPC nova |
| `InvalidAMIID.NotFound` | AMI de outra região | confira `regiao` no `.tfvars` |
| `No valid credential sources found` | nenhuma credencial configurada | `aws configure` ou cole em `~/.aws/credentials` |
| `ERR_CONNECTION_TIMED_OUT` no navegador | o navegador tentou HTTPS, e só a porta 80 está aberta | confirme com `curl`, ou digite o `http://` na barra de endereço |
| a página não abre nem com `curl` | o boot ainda não terminou de instalar o nginx | espere um minuto e tente de novo |
| o plano mostra `-/+` e você não pediu | algum campo imutável mudou | procure `forces replacement` no plano, e **não aplique** |

---

## Os comandos que resolvem quase tudo

```bash
terraform fmt -recursive          # formata
terraform validate                # sintaxe e referências
terraform plan -out=tfplan        # calcula e salva
terraform apply tfplan            # aplica o que você revisou
terraform state list              # o que o estado conhece
terraform state show <endereço>   # um recurso por dentro
terraform output                  # o contrato de saída
terraform graph | dot -Tsvg > g.svg   # o grafo do seu projeto
terraform destroy                 # desliga a conta de luz
```

## Para ir além

- [Linguagem HCL](https://developer.hashicorp.com/terraform/language) · a referência oficial
- [Registry](https://registry.terraform.io) · providers e módulos
- [`moved` e `removed`](https://developer.hashicorp.com/terraform/language/moved) · renomear recurso sem destruir
- [`import`](https://developer.hashicorp.com/terraform/cli/import) · trazer para o código o que foi criado na mão
- [`terraform test`](https://developer.hashicorp.com/terraform/language/tests) · teste de módulo

---

Prof. **Brian Monteiro** · Pós Tech FIAP · SOAT
