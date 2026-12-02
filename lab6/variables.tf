variable "region" {
  type = string
  default = "eu-west-1"
}

variable "access_key" {
  type = string
  sensitive = true
}

variable "secret_key" {
  type = string
  sensitive = true
}

variable "name" {
  type = string
  default = "student_15_16"
}

variable "engine_version" {
  description = "PostgreSQL : 14 laisse RDS choisir la version mineure"
  type = string
  default = "14"
}

variable "bastion_sg_id" {
  description = "ID du SG du bastion, null tant qu'il n'existe pas"
  type = string
  default = null
}
