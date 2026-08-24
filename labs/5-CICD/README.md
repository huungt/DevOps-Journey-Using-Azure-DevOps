# Lab 5: Application CI/CD

This lab provides the final application-only CI/CD pipeline.

## Pipeline

The definition is [pipelines/lab5pipeline.yaml](pipelines/lab5pipeline.yaml). The recommended display name is **DevOps Journey - Application CI-CD**.

It is separate from Terraform so normal application changes cannot modify Azure infrastructure.

## Trigger

Commits to main start the pipeline only for:

- labs/3-Deploy-App-to-ACR/aspnet-core-dotnet-core/**
- labs/5-CICD/pipelines/**

Batching combines queued changes while a run is active. Pull-request validation is disabled in this learning project.

## Build

The Docker task authenticates through acr-service-connection, builds the .NET application, pushes to the devopsjourney-app repository, and tags the image with the Azure Pipelines build ID.

The build ID provides an immutable and traceable image reference.

## Deploy

The Azure CLI task:

1. Authenticates through azure-service-connection.
2. Retrieves AKS administrator credentials.
3. Substitutes the image placeholder.
4. Creates or updates the Application Insights Kubernetes Secret.
5. Applies the manifest and waits for rollout.
6. Displays the resulting pods and service.

## Required configuration

- Azure Resource Manager connection: azure-service-connection
- Docker Registry connection: acr-service-connection
- Variable group: devopsjourney-secrets
- Secret variable: ApplicationInsightsConnectionString

Both service connections use workload identity federation.

## Verify

~~~bash
kubectl get deployment devopsjourney-app \
  --output jsonpath='{.spec.template.spec.containers[0].image}'

kubectl rollout status deployment/devopsjourney-app
kubectl get service devopsjourney-app
~~~

The deployed tag should match the successful pipeline build ID.

Continue with [Lab 6](../6-Testing-Infrastructure/README.md).
