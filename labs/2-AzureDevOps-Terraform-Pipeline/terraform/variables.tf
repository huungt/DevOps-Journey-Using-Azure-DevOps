variable "aks_admin_group_object_id" {
  type        = string
  description = "Admin Group Object ID"
}

variable "subscription_id" {
  type        = string
  description = "Azure Subscription ID"
}

variable "location" {
  type        = string
  description = "Location of Resources"
}

variable "aks_name" {
  type        = string
  description = "AKS Name"
}

variable "kubernetes_version" {
  type        = string
  description = "AKS K8s Version"
}

variable "agent_count" {
  type        = number
  description = "AKS Agent Count"
}

variable "vm_size" {
  type        = string
  description = "AKS VM Size"
}

variable "acr_name" {
  type        = string
  description = "ACR Name"
}

variable "environment" {
  type        = string
  description = "Environment"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the existing Azure resource group"
}

variable "application_insights_name" {
  type        = string
  description = "Name of Application Insights"
}

variable "log_analytics_workspace_name" {
  type        = string
  description = "Name of the Log Analytics workspace"
}

variable "log_analytics_daily_quota_gb" {
  type        = number
  description = "Daily Log Analytics ingestion limit in GB"
  default     = 0.1
}

variable "key_vault_name" {
  type        = string
  description = "Name of the Azure Key Vault"
}