variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "storage_connection_string" {
  type      = string
  sensitive = true
}

variable "allowed_subnet_id" {
  type = string
}
