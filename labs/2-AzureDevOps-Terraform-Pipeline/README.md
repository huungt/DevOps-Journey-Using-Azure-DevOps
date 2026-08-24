# Lab 2: Terraform infrastructure pipeline

This lab provisions and maintains the Azure platform through Terraform and Azure Pipelines.

## Managed resources

- Azure Kubernetes Service and Azure Container Registry
- Log Analytics and workspace-based Application Insights
- Azure Key Vault
- AKS-to-ACR AcrPull role assignment
- Container Insights Data Collection Rule and AKS association

The deployment resource group and backend are created in Lab 1.

## Layout

~~~text
terraform/
├── main.tf
├── providers.tf
├── variables.tf
└── modules/
    ├── acr/
    ├── aks/
    ├── appinsights/
    └── keyvault/
vars/
└── production.tfvars
~~~

Terraform requires version 1.10 or later and AzureRM 4.x. The backend uses Entra ID and stores production.tfstate in Azure Blob Storage.

## Pipeline flow

The definition is [pipelines/lab2pipeline.yaml](pipelines/lab2pipeline.yaml).

1. **Validate** checks formatting and configuration.
2. **Plan** creates and publishes a saved plan.
3. **Apply** downloads and applies that exact plan.

Apply uses the Azure DevOps **production** environment and requires approval. The pipeline has no automatic trigger.

## Local validation

~~~bash
cd labs/2-AzureDevOps-Terraform-Pipeline/terraform
terraform fmt -check -recursive
terraform init -reconfigure -backend-config="use_cli=true"
terraform validate
terraform plan -var-file="../vars/production.tfvars"
~~~

Do not apply locally when Azure DevOps is authoritative.

## Container Insights

Terraform enables the Azure Monitor Agent and creates the required DCR and association. Collection uses ContainerLogV2, the standard stream group, a five-minute interval, and system-namespace exclusions where supported.

~~~bash
AKS_ID="$(az aks show \
  --resource-group DevOps-Journey \
  --name devopsjourney02e53b \
  --query id \
  --output tsv)"

az monitor data-collection rule association list \
  --resource "$AKS_ID" \
  --output table
~~~

Before approval, understand every change, ensure AKS is not unexpectedly replaced, and expect zero destroys unless teardown is intentional.

Continue with [Lab 3](../3-Deploy-App-to-ACR/README.md).
