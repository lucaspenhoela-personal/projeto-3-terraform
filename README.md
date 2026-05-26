# Projeto 3 — Infraestrutura como Código com Terraform

> Servidor web AWS provisionado 100% via código (HCL/Terraform), sem cliques no console.

**Status:** Concluído · **Cloud:** AWS · **IaC:** Terraform 1.15 · **Custo:** $0

## Arquitetura

```
[Código Terraform (.tf)]
        ↓ terraform apply
[AWS API]
        ↓
[VPC default]
   ├── [Security Group: 22 (meu IP), 80 (público)]
   └── [EC2 Ubuntu 24.04 - t3.micro]
              ↓ User Data no boot
        [Nginx + página customizada]
```

## Tecnologias

- **Terraform 1.15** — Infrastructure as Code
- **HCL** — HashiCorp Configuration Language
- **AWS Provider** — versão 5.x
- **AWS EC2** — instância Ubuntu 24.04 t3.micro
- **User Data** — script bash executado no boot

## Estrutura dos arquivos

- `provider.tf` — configuração do provider AWS e versão do Terraform
- `variables.tf` — definição das variáveis (com defaults onde faz sentido)
- `terraform.tfvars` — valores reais das variáveis (NÃO versionado)
- `example.tfvars` — exemplo pra clonar (versionado, sem dados reais)
- `main.tf` — recursos: data sources, Security Group, EC2
- `outputs.tf` — informações úteis após o apply (IP, comando SSH, URL)

## Como reproduzir

**Pré-requisitos:**
- AWS CLI configurada (`aws configure`)
- Terraform >= 1.5.0 instalado
- Key pair criada no console AWS

**Workflow:**

```bash
# 1. Configurar variáveis
cp example.tfvars terraform.tfvars
# edite com seu IP e nome da key pair

# 2. Inicializar (baixa o provider AWS)
terraform init

# 3. Formatar código
terraform fmt

# 4. Validar sintaxe
terraform validate

# 5. Ver o que será criado (sem criar ainda)
terraform plan

# 6. Aplicar (cria os recursos de verdade)
terraform apply

# 7. Acessar o output 'website_url' no navegador

# 8. Quando terminar, destruir TUDO
terraform destroy
```

## O que aprendi

**Idempotência do Terraform.** No primeiro `apply` a criação da EC2 falhou, mas o Security Group já tinha sido criado. No segundo `apply`, o Terraform identificou isso pelo state e criou apenas o que faltava — sem duplicar recursos. Mostrou na prática a diferença entre IaC declarativo e scripts imperativos.

**InvalidParameterCombination com t2.micro.** Algumas AZs de us-east-1 não oferecem mais `t2.micro` — só `t3.micro`. Solução: trocar o tipo de instância (ambos no Free Tier). Lição: ler a mensagem completa de erro da AWS API, ela costuma indicar exatamente o problema e até sugerir o comando de diagnóstico.

**State file é sensível.** O `terraform.tfstate` contém IDs, IPs e às vezes credenciais. Junto com `terraform.tfvars` (que pode ter IPs, nomes de chaves), o `.gitignore` é a primeira coisa a criar num projeto Terraform — antes mesmo do primeiro `git add`.

**Variáveis com e sem default.** Variáveis com `default` ficam opcionais; sem default, o Terraform exige o valor (ou via `.tfvars`, ou via prompt). Estratégia: defaults pra coisas razoavelmente fixas (região, nome do projeto), sem default pra coisas que mudam por usuário (meu IP, nome da key pair).

## Comparação com o Projeto 2

| Aspecto | Projeto 2 (manual + bash) | Projeto 3 (Terraform) |
|---------|---------------------------|------------------------|
| Criação da instância | Cliques no console | `terraform apply` |
| Tempo pra recriar do zero | ~5 minutos de cliques | ~30 segundos |
| Risco de erro humano | Alto (esquecer Security Group, etc.) | Baixo (código revisado) |
| Versionamento de mudanças | Inexistente | Git + diff dos `.tf` |
| Destruir tudo | Várias telas no console | `terraform destroy` |

## Custo

**$0,00** — t3.micro dentro do Free Tier. `terraform destroy` executado ao final pra zerar gastos imediatamente.

## Próximas iterações

- Migrar state pra backend remoto (S3 + DynamoDB lock) — necessário pra trabalho em equipe
- Separar em módulos reutilizáveis (vpc, security, compute)
- Multi-environment via workspaces (dev/prod)
- Pipeline CI/CD com GitHub Actions (`terraform plan` no PR, `apply` no merge)
- Adicionar Cost Estimation no pipeline (Infracost)

---

**Lucas Ribeiro Penhoela** · [LinkedIn](https://www.linkedin.com/in/lucas-ribeiro-penhoela-a4b429258) · [GitHub](https://github.com/lucaspenhoela-personal)
