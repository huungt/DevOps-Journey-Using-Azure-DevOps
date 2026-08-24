# Lab 1: Initial setup

This lab prepares the Azure and Azure DevOps resources required before Terraform deploys the platform.

## Outcomes

- Azure DevOps organization, project, and Azure Repos repository
- Federated Azure Resource Manager connection named **azure-service-connection**
- Deployment resource group named **DevOps-Journey**
- Remote Terraform state storage
- Microsoft Entra ID group for AKS administrators

## Remote state

| Setting | Value |
| --- | --- |
| Resource group | devops-journey-tfstate-rg |
| Storage account | devopsjourney02e53b |
| Container | tfstate |
| State key | production.tfstate |

The service connection needs deployment access and Storage Blob Data Contributor on the state storage account.

## AKS administrator group

The security group is **devops-journey-aks-admins**. Its object ID is passed through production.tfvars.

~~~bash
az ad group show \
  --group devops-journey-aks-admins \
  --query "{Name:displayName,ObjectId:id}" \
  --output table
~~~

## Service connections

- **azure-service-connection**: Terraform, Azure CLI, and AKS deployment.
- **acr-service-connection**: Docker pushes to ACR.

Both use workload identity federation. Do not commit credentials, tokens, or state.

Continue with [Lab 2](../2-AzureDevOps-Terraform-Pipeline/README.md).
