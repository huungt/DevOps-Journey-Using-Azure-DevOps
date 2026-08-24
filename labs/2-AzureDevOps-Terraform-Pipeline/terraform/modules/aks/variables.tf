variable "resource_group_name" {
  type        = string
  description = "Resource Group name"
}

variable "name" {
  type        = string
  description = "AKS cluster name"
}

variable "location" {
  type        = string
  description = "Azure region for the AKS cluster"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version used by the AKS cluster"
}

variable "agent_count" {
  type        = number
  description = "Number of nodes in the default node pool"
}

variable "vm_size" {
  type        = string
  description = "Virtual machine size for the AKS nodes"
}

variable "aks_admin_group_object_id" {
  type        = string
  description = "Object ID of the Entra ID group containing the AKS administrators"
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Resource ID of the Log Analytics workspace used by Container Insights"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
}