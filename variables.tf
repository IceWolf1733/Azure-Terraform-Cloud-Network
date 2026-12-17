variable "project_name" {
  description = "Proje adi"
  type        = string
  default     = "mediapipeline"
}

variable "environment" {
  description = "Calisma ortami (dev, prod)"
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure veri merkezi bolgesi"
  type        = string
  default     = "East Asia" # Hong Kong veri merkezi
}
