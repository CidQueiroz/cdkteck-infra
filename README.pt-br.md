<div align="center">

# 🏗️ CDK TECK - Infraestrutura como Código (IaC) para OCI
### Infraestrutura Declarativa para o Ecossistema Cloud CDK TECK na Oracle Cloud (OCI)

![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![OCI](https://img.shields.io/badge/Oracle_Cloud-OCI-F80000?style=for-the-badge&logo=oracle&logoColor=white)
![DevOps](https://img.shields.io/badge/DevOps-Principles-007BFF?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

</div>

---

## 🏛️ Visão Geral da Arquitetura

Este repositório contém a solução completa de **Infraestrutura como Código (IaC)** para implantar o ecossistema de aplicações CDK TECK na **Oracle Cloud Infrastructure (OCI)**. Usando **Terraform**, ele define e provisiona de forma declarativa todos os recursos de nuvem necessários, garantindo um ambiente consistente, reproduzível e versionado.

A arquitetura foi projetada para ser escalável e segura, fornecendo recursos dedicados para aplicações web, bancos de dados e cargas de trabalho de MLOps. Esta abordagem IaC é um pilar da filosofia DevOps do projeto, permitindo um gerenciamento de infraestrutura automatizado e confiável.

---

## 🗺️ Diagrama da Arquitetura de Nuvem

O diagrama a seguir ilustra a arquitetura de alto nível dos recursos provisionados por esta configuração do Terraform na OCI.

```mermaid
graph LR
    subgraph "Nuvem OCI"
        direction TB
        VCN(VCN: cdkteck_vcn)

        subgraph "Sub-redes Públicas"
            direction LR
            LB_Subnet(Sub-rede do Load Balancer)
            WebApp_Subnet(Sub-rede das Aplicações Web)
        end

        subgraph "Sub-redes Privadas"
            direction LR
            DB_Subnet(Sub-rede do Banco de Dados)
            MLOps_Subnet(Sub-rede de MLOps)
        end

        LB(Load Balancer) --> VM1
        LB --> VM2
        LB --> VM3
        LB --> VM4

        VCN -- contém --> LB_Subnet
        VCN -- contém --> WebApp_Subnet
        VCN -- contém --> DB_Subnet
        VCN -- contém --> MLOps_Subnet

        subgraph "Instâncias de Computação"
            VM1(VM 1)
            VM2(VM 2)
            VM3(VM 3)
            VM4(VM 4)
        end

        subgraph "Ambiente de MLOps"
            DS_VM(VM de Data Science)
        end

        subgraph "Camada de Banco de Dados"
            ADB(Autonomous DB)
        end

        WebApp_Subnet -- hospeda --> VM1 & VM2 & VM3 & VM4
        LB_Subnet -- hospeda --> LB
        DB_Subnet -- hospeda --> ADB
        MLOps_Subnet -- hospeda --> DS_VM

        VM1 -- comunica-se com --> ADB
        DS_VM -- comunica-se com --> ADB
    end

    style VCN fill:#F80000,stroke:#fff,stroke-width:2px,color:#fff
    style ADB fill:#007BFF,stroke:#fff,stroke-width:2px,color:#fff
```

---

## 📦 Recursos Provisionados

Esta configuração criará os seguintes recursos chave em sua tenancy da OCI:

-   **Rede (Networking):**
    -   1x Virtual Cloud Network (VCN)
    -   Sub-redes Públicas e Privadas para segurança em camadas.
    -   Internet Gateway, NAT Gateway e Tabelas de Rota.
    -   Listas de Segurança abrangentes para controlar o fluxo de tráfego.
-   **Computação (Compute):**
    -   4x Instâncias de Computação (VMs) para hospedar as aplicações.
    -   1x Instância de Computação para Data Science / MLOps.
-   **Balanceamento de Carga (Load Balancing):**
    -   1x Load Balancer Flexível para distribuir o tráfego para as VMs das aplicações.
-   **Banco de Dados (Database):**
    -   1x Oracle Autonomous Database para dados de produção e armazenamento de vetores.
-   **Data Science:**
    -   1x Projeto de OCI Data Science e ambiente de Notebook Session.

---

## ⚙️ Como Aplicar esta Configuração

### Pré-requisitos

1.  **Terraform CLI:** Tenha o Terraform instalado (v1.0.0+).
2.  **Conta OCI:** Você precisa de uma conta na OCI com as permissões necessárias para criar recursos.
3.  **Chaves de API da OCI:** Um par de chaves de API da OCI deve ser gerado e configurado para seu usuário.

### 1. Clone o Repositório

```bash
git clone https://github.com/CidQueiroz/cdkteck-infra.git
cd cdkteck-infra
```

### 2. Configure as Variáveis

Crie um arquivo `terraform.tfvars` copiando o `terraform.tfvars.example` (se existir) ou criando um novo. Este arquivo conterá os detalhes específicos da sua tenancy OCI.

**Exemplo `terraform.tfvars`:**
```hcl
# Este é um arquivo secreto e NÃO DEVE ser comitado no Git.
tenancy_ocid         = "ocid1.tenancy.oc1..xxxx"
user_ocid            = "ocid1.user.oc1..xxxx"
fingerprint          = "xx:xx:xx:xx:xx:xx"
private_key_path     = "/path/to/your/oci_api_key.pem"
region               = "sa-saopaulo-1"
compartment_ocid     = "ocid1.compartment.oc1..xxxx"
ssh_public_key       = "ssh-rsa AAAA..."
```

### 3. Inicialize o Terraform

Este comando baixa os plugins necessários do provedor OCI.

```bash
terraform init
```

### 4. Planeje a Implantação

Revise as mudanças que o Terraform fará em sua infraestrutura.

```bash
terraform plan
```

### 5. Aplique a Configuração

Provisione os recursos na OCI.

```bash
terraform apply
```

---

## 🗂️ Estrutura de Arquivos

-   `main.tf`: Ponto de entrada principal, configura o provedor OCI.
-   `variables.tf`: Declara todas as variáveis de entrada.
-   `network.tf`: Define todos os recursos de rede (VCN, sub-redes, gateways).
-   `compute.tf`: Define as máquinas virtuais das aplicações.
-   `database.tf`: Define o Oracle Autonomous Database.
-   `load_balancer.tf`: Define o load balancer público.
-   `oci_mlops.tf`: Define os recursos do ambiente de Data Science e MLOps.
-   `terraform.tfvars`: Contém os valores das variáveis específicas do usuário (deve estar no `.gitignore`).

---

## 🔄 Filosofia de CI/CD

Embora este repositório possa ainda não ter um pipeline de CI/CD para IaC totalmente configurado, a abordagem pretendida é:

1.  **Plano no Pull Request:** Quando um pull request é aberto, uma GitHub Action aciona `terraform plan` para mostrar uma prévia das mudanças na infraestrutura.
2.  **Aplicação no Merge:** Ao mesclar o pull request na `main`, um segundo workflow aciona `terraform apply` para executar as mudanças, garantindo que o estado da infraestrutura sempre corresponda à branch principal.

Esta abordagem GitOps traz o mesmo nível de automação e confiabilidade para a infraestrutura que se aplica ao código da aplicação.
