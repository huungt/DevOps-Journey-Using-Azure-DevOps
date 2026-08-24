# Azure InSpec Infrastructure Tests

This Chef InSpec profile validates the Azure infrastructure used by the DevOps Journey project.

## Tested resources

The profile verifies:

- AKS exists and uses the expected Kubernetes version, node count, Free tier, and Azure CNI Overlay.
- ACR exists, uses the Basic SKU, and has its administrator account disabled.
- Key Vault exists with RBAC authorization and soft delete enabled.
- The Application Insights connection string secret exists in Key Vault.

## Requirements

- Azure CLI
- Chef InSpec 5.24 or later
- An Azure service principal with:
  - Reader on the `DevOps-Journey` resource group
  - Key Vault Secrets User on `devopsjourney02e53b-kv`

## Install profile dependencies

Run these commands from the InSpec profile directory:

```bash
inspec vendor .
inspec check .
```

The generated `vendor/` directory is excluded from Git. The `inspec.lock` file is committed to keep the dependency version reproducible.

## Authentication

Set the required credentials as environment variables:

```bash
export AZURE_SUBSCRIPTION_ID="<subscription-id>"
export AZURE_TENANT_ID="<tenant-id>"
export AZURE_CLIENT_ID="<client-id>"
export AZURE_CLIENT_SECRET="<client-secret>"
```

Never commit these values or store them in Terraform variable files.

For local learning, use a temporary service principal with least-privilege access and delete it immediately after testing.

## Run the tests

Run this command from the repository root:

```bash
inspec exec \
  labs/6-Testing-Infrastructure/azure-inspec-tests \
  --target "azure://${AZURE_TENANT_ID}/${AZURE_SUBSCRIPTION_ID}" \
  --reporter cli
```

Expected result:

```text
Profile Summary: 4 successful controls, 0 control failures
Test Summary: 16 successful, 0 failures
```

## Azure DevOps

The primary Lab 6 pipeline uses Azure CLI tests with workload identity federation. This avoids storing a long-lived client secret in Azure DevOps.

The InSpec profile is retained as an additional local compliance-testing exercise.