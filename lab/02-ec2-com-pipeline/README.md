# Exemplo 02 · a mesma EC2, com estrutura de projeto

Mesma infraestrutura do exemplo 01. O que muda é tudo em volta:

| | exemplo 01 | exemplo 02 |
|---|---|---|
| estado | local, no seu disco | S3 com lock nativo, por ambiente |
| rede | cinco recursos escritos à mão | um módulo, pinado por commit |
| recursos | soltos no `main.tf` | dentro de um módulo |
| ambientes | um só | `envs/dev` e `envs/prod` |
| regras de porta | bloco fixo | mapa com `for_each`, indexado por nome |
| apply | na sua mão | pipeline, com plano aprovado |

---

## A estrutura

```
02-ec2-com-pipeline/
├── main.tf           as duas chamadas de módulo, e nada mais
├── variables.tf      a entrada deste ambiente
├── outputs.tf        o que este estado expõe
├── versions.tf       required_version e required_providers
├── providers.tf      região, credencial e tags automáticas
├── backend.tf        backend S3 vazio: os valores entram no init
├── data.tf           as consultas (AMI e conta atual)
├── locals.tf         prefixo de nome e as tags obrigatórias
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

## Dois módulos, duas origens

Este exemplo chama dois módulos, e eles são diferentes de propósito:

| módulo | origem | quando usar |
|---|---|---|
| `rede` | repositório Git externo, pinado por commit | o problema é comum e alguém já resolveu |
| `servidor_web` | `./modules/servidor_web`, local | o problema é seu, e o código mora com o projeto |

As duas chamadas estão no `main.tf`, mesmo com o módulo local tendo arquivos
próprios. Isso é o Standard Module Structure da HashiCorp: chamada de módulo
vai no arquivo principal, para ele responder sozinho a pergunta "o que existe
neste ambiente?".

### O módulo de rede, e o `?ref=`

```hcl
source = "github.com/brianmonteiro54/terraform-aws-vpc-network//modules/vpc?ref=c54c9bc..."
```

É o mesmo módulo dos projetos das fases 3 e 5. Duas coisas para notar:

- **o `//`** separa o repositório do caminho do módulo dentro dele
- **o `?ref=`** fixa o código num commit. Se apontasse para `main`, qualquer
  commit lá mudaria o seu plano sem ninguém tocar neste repositório. Tag
  também serve e é mais legível (`?ref=v1.4.0`); hash é mais imutável, porque
  tag pode ser movida de lugar

Os cinco recursos de rede do exemplo 01 continuam existindo. Só não são mais
problema seu: o módulo cria VPC, gateway, subnets, tabelas de rota e
associações, e sabe fatiar o CIDR por zona de disponibilidade.

Dois parâmetros valem explicação:

- `enable_private_subnets = false` · subnet privada sem NAT é beco sem saída, e
  a instância não alcançaria o repositório para instalar o nginx
- `enable_nat_gateway = false` · NAT gateway cobra por hora, mesmo parado.
  Nada aqui precisa de um. É a decisão de FinOps mais barata que existe:
  não criar o recurso

### O módulo do servidor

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

## Decisões de escopo

Quatro recursos de uma arquitetura real ficaram de fora, e isso é deliberado:
cada um deles custa dinheiro ou tempo de aula sem acrescentar nada à lição.
Abaixo, o que muda quando o projeto é de produção.

| tema | aqui | em produção |
|---|---|---|
| **TLS** | só HTTP na porta 80 | certificado no ACM e um load balancer na frente. A instância continua servindo HTTP, dentro da rede privada |
| **Rede privada** | uma subnet pública, sem NAT | aplicação e banco em subnet privada, NAT para a saída, e endpoints de S3 e DynamoDB para não pagar tráfego por fora |
| **Proteção contra destruição** | desligada: a instância é descartável | `lifecycle { prevent_destroy = true }` no que é irrecuperável, como banco de dados e bucket de estado |
| **Segredo** | não existe nenhum neste código | variável de ambiente, cofre ou valor efêmero, lido por `data` em tempo de plan |

### Sobre o `prevent_destroy`

Vale o detalhe porque pega muita gente: o bloco `lifecycle` **não aceita
variável**. Isto não compila:

```hcl
lifecycle {
  prevent_destroy = var.proteger   # erro
}
```

O bloco é avaliado antes de os valores existirem. Quando você precisa da trava
só em produção, as saídas são duas: escrever o valor literal dentro do módulo
que só o ambiente de produção chama, ou separar o recurso protegido num
diretório próprio. O comentário no fim de
[`modules/servidor_web/main.tf`](modules/servidor_web/main.tf) registra isso
junto ao código.

### Sobre o TLS, e o tempo esgotado no navegador

Abrir a página pode dar `ERR_CONNECTION_TIMED_OUT` mesmo com a instância no ar.
O motivo não é a AWS: navegador moderno tenta **HTTPS primeiro**, a porta 443
não está aberta no grupo de segurança, e a tentativa expira antes de ele voltar
para HTTP.

A verificação que não depende disso:

```bash
curl -s "$(terraform output -raw url)" | head -5
```

Se quiser ver no navegador, digite o `http://` na barra de endereço, ou use uma
janela anônima. Abrir TLS na própria instância seria pior para a aula: exigiria
certificado autoassinado e um aviso de segurança na tela.
