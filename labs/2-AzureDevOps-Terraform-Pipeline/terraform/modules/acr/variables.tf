variable "name" {
  type        = string
  description = "AKS cluster name"
}

variable "location" {
  type        = string
  description = "Azure region for the AKS cluster"
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group name"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
}