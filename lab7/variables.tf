variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "access_key" {
  type      = string
  sensitive = true
}

variable "secret_key" {
  type      = string
  sensitive = true
}

variable "prefix" {
  description = "Préfixe unique du binôme"
  type        = string
  default     = "student-15-16"
}
