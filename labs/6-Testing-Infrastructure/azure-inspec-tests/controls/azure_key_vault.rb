resource_group = input(
  'resource_group',
  value: 'DevOps-Journey',
  description: 'Azure resource group'
)

key_vault_name = input(
  'key_vault_name',
  value: 'devopsjourney02e53b-kv',
  description: 'Azure Key Vault name'
)

secret_name = input(
  'key_vault_secret_name',
  value: 'ApplicationInsightsConnectionString',
  description: 'Required Key Vault secret'
)

control 'azure-key-vault-01' do
  impact 1.0
  title 'Azure Key Vault is configured securely'
  desc 'Verifies that Key Vault is provisioned with RBAC and soft delete enabled.'

  describe azure_key_vault(
    resource_group: resource_group,
    name: key_vault_name
  ) do
    it { should exist }
    its('properties.provisioningState') { should cmp 'Succeeded' }
    its('properties.enableRbacAuthorization') { should cmp true }
    its('properties.enableSoftDelete') { should cmp true }
  end
end

control 'azure-key-vault-02' do
  impact 1.0
  title 'Application Insights connection string exists in Key Vault'
  desc 'Verifies that the Application Insights connection string secret exists.'

  describe azure_key_vault_secret(
    vault_name: key_vault_name,
    secret_name: secret_name
  ) do
    it { should exist }
  end
end