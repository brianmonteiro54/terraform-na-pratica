# Exemplo 02 · a mesma EC2, com estrutura de projeto

Mesma infraestrutura do exemplo 01. O que muda é tudo em volta:

| | exemplo 01 | exemplo 02 |
|---|---|---|
| estado | local, no seu disco | S3 com lock nativo, por ambiente |
| recursos | soltos no `main.tf` | dentro de um módulo |
| ambientes | um só | `envs/dev` e `envs/prod` |
| regras de porta | bloco fixo | mapa com `for_each`, indexado por nome |
| apply | na sua mão | pipeline, com plano aprovado |

---

## A estrutura

```
02-ec2-com-pipeline/
├── providers.tf      versão do Terraform e do provider, tags automáticas
├── backend.tf        backend S3 vazio: os valores entram no init
├── data.tf           as consultas (AMI, VPC, subnets, conta atual)
├── locals.tf         prefixo de nome e as tags obrigatórias
├── main.tf           SÓ chamada de módulo. Nenhum recurso solto
├── variables.tf      a entrada deste ambiente
├── outputs.tf        o que este estado expõe
├── .tflint.hcl       o que o validate não pega
│
├── modules/
│   └── servidor_web/     o módulo: grupo de segurança, regras e instância
│
└── envs/
    ├── dev/     backend.hcl + terraform.tfvars
    └── prod/    backend.hcl + terraform.tfvars
```

**Um diretório é um estado, e um estado é um raio de dano.** `envs/dev` e
`envs/prod` apontam para chaves diferentes no bucket. Um apply errado no dev
não alcança o prod. Ambiente é diretório, nunca branch: branch de ambiente
envelhece mal e ninguém sabe mais o que está onde.

---

## Rodando

```bash
export TF_BACKEND_BUCKET=o-nome-do-seu-bucket   # veja o README da raiz

terraform init \
  -backend-config=envs/dev/backend.hcl \
  -backend-config="bucket=$TF_BACKEND_BUCKET"

terraform plan -var-file=envs/dev/terraform.tfvars -out=tfplan
terraform apply tfplan
terraform output

terraform destroy -var-file=envs/dev/terraform.tfvars
```

Repare no que mudou em relação ao exemplo 01: três comandos agora carregam o
ambiente no próprio parâmetro. O `init` diz onde o estado mora, o `plan` diz
quais valores usar, e o `apply` recebe o plano já calculado.

Antes de abrir o pull request, rode o que o CI vai rodar:

```bash
terraform fmt -check -recursive .
terraform validate
tflint --recursive          # se tiver o tflint instalado
```

### Por que o apply usa um arquivo

`terraform plan -out=tfplan` grava o plano. `terraform apply tfplan` executa
**aquele** arquivo, sem recalcular. Entre o seu "li o plano e está ok" e o
apply, o mundo pode mudar: alguém sobe um recurso, alguém mexe no console.
Aplicando o plano salvo, o que acontece é o que você aprovou, e nada mais.

Se o estado mudou nesse meio tempo, o Terraform recusa o plano e manda
planejar de novo. É o comportamento certo.

---

## O módulo

[`modules/servidor_web/`](modules/servidor_web/) tem os três arquivos que todo
módulo tem:

| arquivo | papel |
|---|---|
| `variables.tf` | a entrada, o contrato de quem usa |
| `main.tf` | o corpo |
| `outputs.tf` | a saída, o contrato de quem consome |

Três regras que ele segue, e que valem para os seus:

1. **não declara provider nem backend.** Isso é do ambiente que o chama
2. **não consulta a conta.** Recebe `vpc_id`, `subnet_id` e `ami_id` prontos
3. **uma responsabilidade.** Se começar a fazer duas coisas, são dois módulos

E uma regra do que **não** fazer: não crie módulo para um recurso só. Isso é
indireção, não reuso.

### O `for_each` da live, em código de verdade

As regras de entrada vêm de um mapa, não de uma lista:

```hcl
regras_de_entrada = {
  http = { porta = 80, cidr = "0.0.0.0/0",      descricao = "HTTP publico" }
  ssh  = { porta = 22, cidr = "203.0.113.4/32", descricao = "SSH do meu IP" }
}
```

No estado, cada regra fica endereçada pelo **nome**:

```
aws_vpc_security_group_ingress_rule.entrada["http"]
aws_vpc_security_group_ingress_rule.entrada["ssh"]
```

Faça o teste: descomente o bloco `ssh` em `envs/dev/terraform.tfvars`, ponha o
seu IP (`curl -s https://checkip.amazonaws.com`) e rode o plan. Só nasce a
regra `ssh`. A regra `http` não é tocada.

Com uma **lista** e `count`, tirar o item do meio reindexaria todos os
seguintes, e regras que ninguém tocou seriam destruídas e recriadas. A chave é
o nome, não a posição.

---

## Diferença entre os ambientes

Compare os dois `terraform.tfvars`:

| | dev | prod |
|---|---|---|
| `tipo_instancia` | `t3.micro` | `t3.small` |
| chave do estado | `live-terraform/dev/terraform.tfstate` | `live-terraform/prod/terraform.tfstate` |

É isso. **O que muda entre ambientes é dado, não código.** No dia em que
mudar código, você tem dois projetos, não dois ambientes.

Em projeto de verdade, prod ainda ganha bucket e conta separados, com
credencial própria. Aqui ficou a mesma conta para o laboratório rodar na
Academy.

---

## O que este exemplo **não** faz, e por quê

- **`prevent_destroy`.** O checklist da live manda ligar no que é
  irrecuperável: banco, bucket de estado. Uma EC2 web descartável não é o
  caso. E tem uma limitação que surpreende: `lifecycle` **não aceita
  variável**, porque é avaliado antes de os valores existirem. O comentário no
  fim de [`modules/servidor_web/main.tf`](modules/servidor_web/main.tf)
  explica o que fazer quando você precisa da trava só em produção.
- **VPC própria.** Usa a default da conta, para a aula caber no tempo. Rede é
  assunto de uma live inteira.
- **Segredo.** Não tem nenhum aqui. Quando tiver, o lugar é variável de
  ambiente, cofre ou valor efêmero: nunca `default`, nunca `.tfvars`
  versionado.
