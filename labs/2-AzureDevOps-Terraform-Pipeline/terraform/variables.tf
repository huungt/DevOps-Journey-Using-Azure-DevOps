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
