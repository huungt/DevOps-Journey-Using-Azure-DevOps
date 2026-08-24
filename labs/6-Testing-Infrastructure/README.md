# Lab 6: Infrastructure testing

This lab validates the deployed Azure and Kubernetes environment.

## Primary pipeline tests

The definition is [pipelines/lab6pipeline.yaml](pipelines/lab6pipeline.yaml). The recommended display name is **DevOps Journey - Infrastructure Tests**.

It runs manually and authenticates through the federated azure-service-connection. No long-lived client secret is required.

The Bash suite verifies:

1. AKS provisioning succeeded.
2. AKS is running.
3. ACR uses Basic.
4. ACR administrator access is disabled.
5. Key Vault uses Azure RBAC.
6. Application Insights uses the expected Log Analytics workspace.
7. The application has one available replica.
8. The Kubernetes Service is a LoadBalancer.
9. The public endpoint returns HTTP 200.

Results are written as JUnit XML and published to the Azure DevOps Tests view. Failed assertions fail the pipeline.

## Run locally

~~~bash
chmod +x labs/6-Testing-Infrastructure/scripts/infrastructure-tests.sh

TEST_RESULTS_FILE="/tmp/infrastructure-test-results.xml" \
  ./labs/6-Testing-Infrastructure/scripts/infrastructure-tests.sh
~~~

Resource names can be overridden with environment variables defined at the top of the script.

## Optional Chef InSpec profile

The [azure-inspec-tests](azure-inspec-tests/README.md) profile is an additional compliance-as-code exercise for AKS, ACR, and Key Vault.

It works locally with Chef InSpec 5.24 and inspec-azure. Because the legacy Train Azure driver requires client credentials, the profile remains a local exercise. The Azure DevOps pipeline instead uses Azure CLI with workload identity federation.

Use least-privilege roles and delete temporary credentials immediately after testing.

Continue with [Lab 7](../7-Monitoring-and-Alerting/README.md).
