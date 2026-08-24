# Azure InSpec infrastructure tests

This optional Chef InSpec profile validates selected Azure resources.

## Controls

- AKS exists and uses the expected Kubernetes version, node count, Free tier, and Azure CNI Overlay.
- ACR exists, uses Basic, has completed provisioning, and has administrator access disabled.
- Key Vault exists with successful provisioning, Azure RBAC, and soft delete.
- The ApplicationInsightsConnectionString secret exists in Key Vault.

## Requirements

- Azure CLI
- Chef InSpec 5.24 or later
- Temporary service principal with Reader on the DevOps-Journey resource group
- Key Vault Secrets User on devopsjourney02e53b-kv

The client secret is required by the legacy Train Azure driver. Never commit or reuse it.

## Install dependencies

~~~bash
inspec vendor labs/6-Testing-Infrastructure/azure-inspec-tests
inspec check labs/6-Testing-Infrastructure/azure-inspec-tests
~~~

The vendor directory is excluded from Git. inspec.lock is committed for reproducibility.

## Authentication

~~~bash
export AZURE_SUBSCRIPTION_ID="<subscription-id>"
export AZURE_TENANT_ID="<tenant-id>"
export AZURE_CLIENT_ID="<client-id>"
export AZURE_CLIENT_SECRET="<client-secret>"
~~~

## Run

~~~bash
inspec exec \
  labs/6-Testing-Infrastructure/azure-inspec-tests \
  --target "azure://$AZURE_TENANT_ID/$AZURE_SUBSCRIPTION_ID" \
  --reporter cli
~~~

Expected result:

~~~text
Profile Summary: 4 successful controls, 0 control failures
Test Summary: 16 successful, 0 failures
~~~

Delete the temporary service principal and role assignments, then clear the shell:

~~~bash
unset AZURE_SUBSCRIPTION_ID
unset AZURE_TENANT_ID
unset AZURE_CLIENT_ID
unset AZURE_CLIENT_SECRET
~~~

The primary Azure DevOps test pipeline uses workload identity federation and does not use this secret-based path.
