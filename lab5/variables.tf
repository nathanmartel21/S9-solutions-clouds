variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets publics de l'ALB, dans 2 zones différentes"
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "apps" {
  description = "Applications et priorité de leur règle"
  type = map(number)
  default = {
    nginx  = 10
    tomcat = 20
  }
}
