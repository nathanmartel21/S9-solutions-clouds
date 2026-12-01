variable "name" {
  type = string
}

variable "instance_type" {
  type = string
  default = "t2.micro"
}

variable "vpc_id" {
  type = string
}

variable "availability_zone" {
  type = string
}

variable "public_key_path" {
  type = string
}

variable "ip" {
  type = string
}

variable "min_size" {
  description = "Nombre minimum de VM dans l'ASG"
  type = number
}

variable "max_size" {
  description = "Nombre maximum de VM dans l'ASG"
  type = number

  validation {
    condition = var.max_size >= var.min_size
    error_message = "max_size doit être supérieur ou égal à min_size."
  }
}
