module "aks" {
  resource_group_name        = var.resource_group_name
  aks_admin_group_object_id  = var.aks_admin_group_object_id
  source                     = "./modules/aks"
  name                       = var.aks_name
  kubernetes_version         = var.kubernetes_version
  agent_count                = var.agent_count
  vm_size                    = var.vm_size
  location                   = var.location
  environment                = var.environment
  log_analytics_workspace_id = module.appinsights.workspace_id
}

module "acr" {
  resource_group_name = var.resource_group_name
  source              = "./modules/acr"
  name                = var.acr_name
  location            = var.location
  environment         = var.environment
}

module "appinsights" {
  source                       = "./modules/appinsights"
  resource_group_name          = var.resource_group_name
  location                     = var.location
  application_insights_name    = var.application_insights_name
  log_analytics_workspace_name = var.log_analytics_workspace_name
  daily_quota_gb               = var.log_analytics_daily_quota_gb
  environment                  = var.environment
}

module "keyvault" {
  source              = "./modules/keyvault"
  name                = var.key_vault_name
  resource_group_name = var.resource_group_name
  location            = var.location
  environment         = var.environment
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_object_id
}