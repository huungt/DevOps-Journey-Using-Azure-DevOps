# Lab 3: Build and publish the application image

This lab packages the sample ASP.NET Core application as a Linux container and publishes it to Azure Container Registry.

## Application

- Target framework: .NET 10
- Build image: mcr.microsoft.com/dotnet/sdk:10.0
- Runtime image: mcr.microsoft.com/dotnet/aspnet:10.0
- Container port: 8080
- ACR repository: devopsjourney-app

The multi-stage [Dockerfile](aspnet-core-dotnet-core/Dockerfile) builds with the SDK image and copies only published output into the runtime image.

## Build and test locally

~~~bash
cd labs/3-Deploy-App-to-ACR/aspnet-core-dotnet-core

docker build \
  --platform linux/amd64 \
  --tag devopsjourney-app:local \
  .

docker run \
  --rm \
  --detach \
  --platform linux/amd64 \
  --name devopsjourney-app-test \
  --publish 8080:8080 \
  devopsjourney-app:local

curl -I http://localhost:8080
docker stop devopsjourney-app-test
~~~

The explicit linux/amd64 platform keeps locally built images compatible with the AKS nodes when using an Apple Silicon Mac.

## Publish manually for validation

~~~bash
az acr login --name devopsjourney02e53bacr

docker tag \
  devopsjourney-app:local \
  devopsjourney02e53bacr.azurecr.io/devopsjourney-app:v1

docker push \
  devopsjourney02e53bacr.azurecr.io/devopsjourney-app:v1
~~~

~~~bash
az acr repository show-tags \
  --name devopsjourney02e53bacr \
  --repository devopsjourney-app \
  --orderby time_desc \
  --output table
~~~

Automated builds use the federated Docker Registry connection **acr-service-connection**. ACR administrator access remains disabled.

Continue with [Lab 4](../4-Deploy-App-AKS/README.md).
