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

resource "azurerm_monitor_data_collection_rule" "container_insights" {
  name                = "MSCI-${var.location}-${var.aks_name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  description         = "Data collection rule for AKS Container Insights"

  destinations {
    log_analytics {
      workspace_resource_id = module.appinsights.workspace_id
      name                  = "ciworkspace"
    }
  }

  data_flow {
    streams      = ["Microsoft-ContainerInsights-Group-Default"]
    destinations = ["ciworkspace"]
  }

  data_sources {
    extension {
      name           = "ContainerInsightsExtension"
      extension_name = "ContainerInsights"
      streams        = ["Microsoft-ContainerInsights-Group-Default"]

      extension_json = jsonencode({
        dataCollectionSettings = {
          interval               = "5m"
          namespaceFilteringMode = "Exclude"
          namespaces             = ["kube-system", "gatekeeper-system", "azure-arc"]
          enableContainerLogV2   = true
        }
      })
    }
  }

  tags = {
    Environment = var.environment
  }
}

resource "azurerm_monitor_data_collection_rule_association" "container_insights" {
  name                    = "ContainerInsightsExtension"
  target_resource_id      = module.aks.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.container_insights.id
  description             = "Associates the Container Insights DCR with the AKS cluster"
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_object_id
}