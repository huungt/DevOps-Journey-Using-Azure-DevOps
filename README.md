# DevOps Journey Using Azure DevOps

This repository provisions Azure infrastructure with Terraform, builds a .NET container, deploys it to Azure Kubernetes Service (AKS), validates the environment, and monitors the application.

The original learning project has been updated to use current tooling, federated identities, and a small cost-conscious Azure environment.

## Architecture

- Azure Repos stores application, infrastructure, Kubernetes, test, and pipeline code.
- Azure Pipelines authenticates through workload identity federation.
- Terraform state is stored in Azure Blob Storage with Microsoft Entra ID authentication.
- Azure Container Registry stores images tagged with the pipeline build ID.
- AKS runs one application replica behind a public load balancer.
- Application Insights receives application telemetry.
- Log Analytics and Container Insights collect AKS health, inventory, and logs.
- Azure Key Vault stores the Application Insights connection string.

## Current stack

| Component | Configuration |
| --- | --- |
| Terraform | Version 1.10 or later, AzureRM 4.x |
| Application | ASP.NET Core on .NET 10 |
| AKS | Free tier, one Standard_D2s_v5 node, Azure CNI Overlay |
| ACR | Basic, administrator account disabled |
| Identity | Entra ID, managed identities, workload identity federation |
| Monitoring | Workspace-based Application Insights and Container Insights |
| Log Analytics | 30-day retention and 0.1 GB daily cap |
| Region | Germany West Central |

## Pipelines

| Pipeline | Definition | Purpose |
| --- | --- | --- |
| DevOps Journey - Terraform Infrastructure | labs/2-AzureDevOps-Terraform-Pipeline/pipelines/lab2pipeline.yaml | Validate, plan, approve, and apply infrastructure |
| DevOps Journey - Application CI-CD | labs/5-CICD/pipelines/lab5pipeline.yaml | Build, publish, and deploy the application |
| DevOps Journey - Infrastructure Tests | labs/6-Testing-Infrastructure/pipelines/lab6pipeline.yaml | Validate Azure and Kubernetes and publish JUnit results |

Infrastructure is separated from application CI/CD so an application change cannot apply Terraform.

## Labs

1. [Initial setup](labs/1-Initial-Setup/README.md)
2. [Terraform infrastructure pipeline](labs/2-AzureDevOps-Terraform-Pipeline/README.md)
3. [Build and publish the image](labs/3-Deploy-App-to-ACR/README.md)
4. [Deploy to AKS](labs/4-Deploy-App-AKS/README.md)
5. [Application CI/CD](labs/5-CICD/README.md)
6. [Infrastructure testing](labs/6-Testing-Infrastructure/README.md)
7. [Monitoring and alerting](labs/7-Monitoring-and-Alerting/README.md)

Review [prerequisites.md](prerequisites.md) before starting.

## Security and cost

- Federated service connections replace stored credentials.
- The Terraform backend uses Entra ID.
- ACR admin access is disabled, Key Vault uses RBAC, and AKS receives scoped AcrPull.
- Terraform apply requires an Azure DevOps production-environment approval.
- AKS uses the Free control-plane tier and one node; ACR uses Basic.
- Log Analytics is capped at 0.1 GB per day.
- Container Insights collects every five minutes and filters common system namespaces where supported.

Stopping AKS reduces compute cost for a short pause, but other resources can still incur charges. For a multi-day pause, review a Terraform destroy plan and use the approved infrastructure pipeline. Keep remote state storage if the environment will be recreated.

## Credits

Adapted from the educational [DevOps Projects repository](https://github.com/NotHarshhaa/DevOps-Projects). Terraform, pipelines, security, runtime, testing, and monitoring were modernized during this lab.
