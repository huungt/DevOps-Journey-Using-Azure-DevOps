subscription_id = "18da5925-c672-4b71-b496-4706f58f2540"

# General
location = "germanywestcentral"
resource_group_name = "DevOps-Journey"

# AKS
aks_admin_group_object_id = "33248758-93c2-48fd-b353-2e2cf00055cb"
aks_name           = "devopsjourney02e53b"
kubernetes_version = "1.35.6"
agent_count        = 1
vm_size            = "Standard_D2s_v5"

# ACR
acr_name = "devopsjourney02e53b"

# Monitoring
application_insights_name       = "devopsjourney02e53b-appi"
log_analytics_workspace_name    = "devopsjourney02e53b-law"
log_analytics_daily_quota_gb    = 0.1

# Key Vault
key_vault_name = "devopsjourney02e53b-kv"

environment = "production"