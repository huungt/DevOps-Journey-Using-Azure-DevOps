resource_group = input(
  'resource_group',
  value: 'DevOps-Journey',
  description: 'Azure resource group'
)

acr_name = input(
  'acr_name',
  value: 'devopsjourney02e53bacr',
  description: 'Azure Container Registry name'
)

control 'azure-acr-01' do
  impact 1.0
  title 'Azure Container Registry is configured securely'
  desc 'Verifies that ACR uses the Basic SKU and has its admin account disabled.'

  describe azure_container_registry(
    resource_group: resource_group,
    name: acr_name
  ) do
    it { should exist }
    its('sku.name') { should cmp 'Basic' }
    its('properties.provisioningState') { should cmp 'Succeeded' }
    its('properties.adminUserEnabled') { should cmp false }
  end
end