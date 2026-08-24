resource_group = input(
  'resource_group',
  value: 'DevOps-Journey',
  description: 'Azure resource group'
)

aks_name = input(
  'aks_name',
  value: 'devopsjourney02e53b',
  description: 'AKS cluster name'
)

control 'azure-aks-01' do
  impact 1.0
  title 'AKS cluster is configured correctly'
  desc 'Verifies the AKS version, node count, networking mode, and pricing tier.'

  describe azure_aks_cluster(
    resource_group: resource_group,
    name: aks_name
  ) do
    it { should exist }
    its('properties.provisioningState') { should cmp 'Succeeded' }
    its('properties.kubernetesVersion') { should cmp '1.35.6' }
    its('properties.agentPoolProfiles.first.count') { should cmp 1 }
    its('properties.networkProfile.networkPlugin') { should cmp 'azure' }
    its('properties.networkProfile.networkPluginMode') { should cmp 'overlay' }
    its('sku.tier') { should cmp 'Free' }
  end
end