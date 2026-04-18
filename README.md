<div align="center">

# 🏗️ CDK TECK - OCI Infrastructure as Code
### Declarative Infrastructure for the CDK TECK Cloud Ecosystem on Oracle Cloud (OCI)

![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![OCI](https://img.shields.io/badge/Oracle_Cloud-OCI-F80000?style=for-the-badge&logo=oracle&logoColor=white)
![DevOps](https://img.shields.io/badge/DevOps-Principles-007BFF?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

</div>

---

## 🏛️ Architectural Overview

This repository contains the complete **Infrastructure as Code (IaC)** solution for deploying the CDK TECK application ecosystem on **Oracle Cloud Infrastructure (OCI)**. Using **Terraform**, it declaratively defines and provisions all necessary cloud resources, ensuring a consistent, reproducible, and version-controlled environment.

The architecture is designed to be scalable and secure, providing dedicated resources for web applications, databases, and MLOps workloads. This IaC approach is a cornerstone of the project's DevOps philosophy, enabling automated and reliable infrastructure management.

---

## 🗺️ Cloud Architecture Diagram

The following diagram illustrates the high-level architecture of the resources provisioned by this Terraform configuration on OCI.

```mermaid
graph LR
    subgraph "OCI Cloud"
        direction TB
        VCN(VCN: cdkteck_vcn)

        subgraph "Public Subnets"
            direction LR
            LB_Subnet(Load Balancer Subnet)
            WebApp_Subnet(Web App Subnet)
        end

        subgraph "Private Subnets"
            direction LR
            DB_Subnet(Database Subnet)
            MLOps_Subnet(MLOps Subnet)
        end

        LB(Load Balancer) --> VM1
        LB --> VM2
        LB --> VM3
        LB --> VM4

        VCN -- contains --> LB_Subnet
        VCN -- contains --> WebApp_Subnet
        VCN -- contains --> DB_Subnet
        VCN -- contains --> MLOps_Subnet

        subgraph "Compute Instances"
            VM1(VM 1)
            VM2(VM 2)
            VM3(VM 3)
            VM4(VM 4)
        end

        subgraph "MLOps Environment"
            DS_VM(Data Science VM)
        end

        subgraph "Database Tier"
            ADB(Autonomous DB)
        end

        WebApp_Subnet -- hosts --> VM1 & VM2 & VM3 & VM4
        LB_Subnet -- hosts --> LB
        DB_Subnet -- hosts --> ADB
        MLOps_Subnet -- hosts --> DS_VM

        VM1 -- talks to --> ADB
        DS_VM -- talks to --> ADB
    end

    style VCN fill:#F80000,stroke:#fff,stroke-width:2px,color:#fff
    style ADB fill:#007BFF,stroke:#fff,stroke-width:2px,color:#fff
```

---

## 📦 Provisioned Resources

This configuration will create the following key resources within your OCI tenancy:

-   **Networking:**
    -   1x Virtual Cloud Network (VCN)
    -   Public & Private Subnets for layered security.
    -   Internet Gateway, NAT Gateway, and Route Tables.
    -   Comprehensive Security Lists to control traffic flow.
-   **Compute:**
    -   4x Compute Instances (VMs) for application hosting.
    -   1x Data Science / MLOps Compute Instance.
-   **Load Balancing:**
    -   1x Flexible Load Balancer to distribute traffic to the application VMs.
-   **Database:**
    -   1x Oracle Autonomous Database for production data and vector storage.
-   **Data Science:**
    -   1x OCI Data Science Project and Notebook Session environment.

---

## ⚙️ How to Apply this Configuration

### Prerequisites

1.  **Terraform CLI:** Ensure you have Terraform installed (v1.0.0+).
2.  **OCI Account:** You need an OCI account with the necessary permissions to create resources.
3.  **OCI API Keys:** An OCI API key pair must be generated and configured for your user.

### 1. Clone the Repository

```bash
git clone https://github.com/CidQueiroz/cdkteck-infra.git
cd cdkteck-infra
```

### 2. Configure Variables

Create a `terraform.tfvars` file by copying the `terraform.tfvars.example` (if one exists) or creating a new one. This file will contain your specific OCI tenancy details.

**Example `terraform.tfvars`:**
```hcl
# This is a secret file and MUST NOT be committed to Git.
tenancy_ocid         = "ocid1.tenancy.oc1..xxxx"
user_ocid            = "ocid1.user.oc1..xxxx"
fingerprint          = "xx:xx:xx:xx:xx:xx"
private_key_path     = "/path/to/your/oci_api_key.pem"
region               = "sa-saopaulo-1"
compartment_ocid     = "ocid1.compartment.oc1..xxxx"
ssh_public_key       = "ssh-rsa AAAA..."
```

### 3. Initialize Terraform

This command downloads the necessary OCI provider plugins.

```bash
terraform init
```

### 4. Plan the Deployment

Review the changes that Terraform will make to your infrastructure.

```bash
terraform plan
```

### 5. Apply the Configuration

Provision the resources on OCI.

```bash
terraform apply
```

---

## 🗂️ File Structure

-   `main.tf`: Main entrypoint, configures the OCI provider.
-   `variables.tf`: Declares all input variables.
-   `network.tf`: Defines all networking resources (VCN, subnets, gateways).
-   `compute.tf`: Defines the application virtual machines.
-   `database.tf`: Defines the Oracle Autonomous Database.
-   `load_balancer.tf`: Defines the public load balancer.
-   `oci_mlops.tf`: Defines the Data Science and MLOps environment resources.
-   `terraform.tfvars`: Contains user-specific variable values (should be in `.gitignore`).

---

## 🔄 CI/CD Philosophy

While this repository may not have a fully configured CI/CD pipeline for IaC yet, the intended approach is:

1.  **Pull Request Plan:** When a pull request is opened, a GitHub Action triggers `terraform plan` to show a preview of the infrastructure changes.
2.  **Merge Apply:** Upon merging the pull request to `main`, a second workflow triggers `terraform apply` to execute the changes, ensuring the infrastructure state always matches the main branch.

This GitOps approach brings the same level of automation and reliability to infrastructure as it does to application code.
