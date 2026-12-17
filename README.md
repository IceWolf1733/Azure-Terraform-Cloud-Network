# 🏗️ Azure Cloud Network & Isolated Storage (Infrastructure as Code)

A production-ready **Infrastructure as Code (IaC)** blueprint built with **Terraform** to provision a secure, segmented Virtual Network (VNet) and network-isolated Storage Account in Microsoft Azure (**East Asia / Hong Kong Region**).

## 📐 Cloud Architecture

```text
[Internet / External Traffic]
       │
       ▼ (HTTPS 443 Only - Filtered by NSG)
┌──────────────────────────────────────────────────────────┐
│  Azure Virtual Network (10.0.0.0/16) - East Asia         │
│                                                          │
│  ┌────────────────────────┐   ┌───────────────────────┐  │
│  │ Subnet: Web API        │   │ Subnet: Worker        │  │
│  │ (10.0.1.0/24)          │   │ (10.0.2.0/24)         │  │
│  │ + Network Security Grp │   │ + Service Endpoint    │  │
│  └────────────────────────┘   └───────────┬───────────┘  │
└───────────────────────────────────────────┼──────────────┘
                                            │ (Private Tunnel)
                                            ▼
                              ┌───────────────────────────┐
                              │ Azure Storage Account     │
                              │ (Public Access: DENIED)   │
                              └───────────────────────────┘

```

## 🛡️ Key Infrastructure Components

* **Resource Group (`azurerm_resource_group`):** Logical container managing lifecycle and regional deployment (`East Asia`).
* **Virtual Network (`azurerm_virtual_network`):** Isolated private network space (`10.0.0.0/16`) divided into functional tiers.
* **Network Segmentation (`azurerm_subnet`):**
  * `snet-web-api` (`10.0.1.0/24`): Dedicated subnet for public-facing API microservices.
  * `snet-worker` (`10.0.2.0/24`): Isolated subnet for background serverless workers with `Microsoft.Storage` Service Endpoints enabled.
* **Network Security Group (`azurerm_network_security_group`):** Stateful firewall attached to the Web API subnet, strictly allowing inbound encrypted **HTTPS (TCP 443)** traffic.
* **Zero-Trust Storage (`azurerm_storage_account`):** Standard LRS storage configured with `default_action = "Deny"` network rules, blocking all public internet access and permitting traffic exclusively from `snet-worker`.

## 📂 Project Structure

* `providers.tf` — Terraform version constraints and `azurerm` provider configuration.
* `variables.tf` — Parameterized inputs for environment, project naming, and Azure region.
* `main.tf` — Core networking, firewall rules, and storage resource definitions.
* `outputs.tf` — Exported resource IDs and primary blob endpoints.

## 🚀 Usage & Validation

```bash
# 1. Initialize Terraform working directory and download AzureRM provider
terraform init

# 2. Format HCL code to canonical standards
terraform fmt

# 3. Validate syntax and resource dependency graph
terraform validate

# 4. Generate dependency graph
terraform graph

```
