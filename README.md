# 🏗️ Enterprise Azure Cloud Network, Security & Container Platform (IaC)

[![Terraform CI Validation](https://github.com)](https://github.com)

A modular, production-grade **Infrastructure as Code (IaC)** blueprint built with **Terraform** to provision a segmented Virtual Network (VNet), Zero-Trust Storage, Azure Key Vault, and an internal Azure Container Apps Environment in Microsoft Azure (**East Asia / Hong Kong Region**).

## 📐 Enterprise Cloud Architecture

```text
[Internet / External Traffic]
       │
       ▼ (HTTPS 443 Only - Filtered by NSG)
┌────────────────────────────────────────────────────────────────────────────┐
│  Azure Virtual Network (10.0.0.0/16) - East Asia (Hong Kong)               │
│                                                                            │
│  ┌──────────────────────┐  ┌──────────────────────┐  ┌──────────────────┐  │
│  │ Subnet: Web API      │  │ Subnet: Worker       │  │ Subnet:          │  │
│  │ (10.0.1.0/24)        │  │ (10.0.2.0/24)        │  │ Container Apps   │  │
│  │ + NSG Firewall       │  │ + Service Endpoints  │  │ (10.0.4.0/23)    │  │
│  └──────────────────────┘  └──────────┬───────────┘  └──────────────────┘  │
└───────────────────────────────────────┼────────────────────────────────────┘
                                        │ (Private Service Tunnel)
                        ┌───────────────┴───────────────┐
                        ▼                               ▼
          ┌───────────────────────────┐   ┌───────────────────────────┐
          │ Azure Storage Account     │   │ Azure Key Vault           │
          │ (Public Access: DENIED)   │   │ (Secrets & Conn Strings)  │
          └───────────────────────────┘   └───────────────────────────┘
```

## 🧩 Modular Architecture & Components

* **`modules/networking`:**
  * **Virtual Network (`10.0.0.0/16`):** Three-tier network isolation separating API ingress (`10.0.1.0/24`), background serverless workers (`10.0.2.0/24`), and containerized workloads (`10.0.4.0/23`).
  * **Network Security Group (NSG):** Stateful firewall enforcing strict inbound HTTPS (`TCP 443`) access.
  * **Azure Container Apps Environment:** VNet-integrated internal compute environment designed to host microservices (such as the [Azure Serverless Media Pipeline](https://github.com)).
* **`modules/security`:**
  * **Azure Key Vault:** Hardware-backed secret management with purge protection enabled and public network access denied (`default_action = "Deny"`).
  * **Automated Secret Injection:** Securely stores the Storage Account connection string directly into Key Vault without exposing credentials in code or logs.
* **Zero-Trust Storage (`azurerm_storage_account`):** Standard LRS storage restricted exclusively to `snet-worker` via Virtual Network Service Endpoints.
* **Automated CI/CD Pipeline:** GitHub Actions workflow automatically running `terraform fmt -check -recursive` and `terraform validate` on every commit.

## 📂 Repository Structure

```text
├── .github/workflows/
│   └── terraform-ci.yml      # Automated CI validation pipeline
├── modules/
│   ├── networking/           # VNet, 3 Subnets, NSG, Container Apps Env
│   └── security/             # Azure Key Vault & Secret Management
├── main.tf                   # Root module orchestration
├── variables.tf              # Parameterized environment & region inputs
├── outputs.tf                # Exported VNet, Key Vault & Container Env IDs
└── providers.tf              # AzureRM provider & version constraints
```

## 🚀 Usage & Validation

```bash
# 1. Initialize root and child modules
terraform init

# 2. Recursively format all HCL files
terraform fmt -recursive

# 3. Validate syntax and cross-module dependencies
terraform validate
```
