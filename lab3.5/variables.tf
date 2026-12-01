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
