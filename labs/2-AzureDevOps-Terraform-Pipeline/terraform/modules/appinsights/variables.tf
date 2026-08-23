variable "resource_group_name" {
  type        = string
  description = "Resource group for Application Insights and Log Analytics"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "application_insights_name" {
  type        = string
  description = "Name of the Application Insights resource"
}

variable "log_analytics_workspace_name" {
  type        = string
  description = "Name of the Log Analytics workspace"
}

variable "daily_quota_gb" {
  type        = number
  description = "Maximum amount of log data ingested per day in GB"
  default     = 0.1
}

variable "environment" {
  type        = string
  description = "Environment tag"
}