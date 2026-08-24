# Lab 4: Deploy the application to AKS

This lab connects the platform components and deploys the containerized application to AKS.

## Infrastructure integration

Terraform configures:

- AcrPull on ACR for the AKS kubelet managed identity;
- workspace-based Application Insights and Log Analytics;
- Key Vault with Azure RBAC;
- AKS monitoring through the Azure Monitor Agent.

Scoping AcrPull to ACR follows least privilege and allows AKS to pull images while registry administrator access remains disabled.

## Kubernetes workload

The final manifest is [../5-CICD/pipelines/scripts/aspnet.yaml](../5-CICD/pipelines/scripts/aspnet.yaml). It defines:

- one Deployment replica;
- CPU and memory requests and limits;
- readiness and liveness probes;
- a public LoadBalancer Service;
- port 8080 in the container and port 80 on the service;
- Application Insights connection string from a Kubernetes Secret;
- OTEL_SERVICE_NAME set to devopsjourney-app.

The pipeline replaces the image placeholder with the immutable ACR image from the current build.

## Validate

~~~bash
az aks get-credentials \
  --resource-group DevOps-Journey \
  --name devopsjourney02e53b \
  --overwrite-existing

kubectl get deployment devopsjourney-app
kubectl get pods --selector app=devopsjourney-app
kubectl get service devopsjourney-app
~~~

~~~bash
APP_IP="$(kubectl get service devopsjourney-app \
  --output jsonpath='{.status.loadBalancer.ingress[0].ip}')"

curl -I "http://$APP_IP/"
~~~

Expected result: one available replica and HTTP 200.

## Secret handling

The Application Insights connection string is stored in Key Vault and exposed to Azure Pipelines as the secret variable **ApplicationInsightsConnectionString**. The pipeline creates or updates the Kubernetes Secret without printing its value.

Never commit the connection string or place it directly in the manifest.

Continue with [Lab 5](../5-CICD/README.md).
