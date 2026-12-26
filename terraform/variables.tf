variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for resource group"
  type        = string
  default     = "centralindia"
}

variable "resource_location" {
  description = "Allowed Azure region for project resources"
  type        = string
  default     = "indonesiacentral"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "jaswan-notes-api"
}

variable "image_tag" {
  description = "Docker image tag"
  type        = string
  default     = "v1"
}

variable "container_port" {
  description = "Port on which Flask application runs"
  type        = number
  default     = 5000
}
