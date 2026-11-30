variable "region" {
  description = "Région AWS"
  type = string
  default = "eu-west-3"
}

variable "access_key" {
  type = string
  sensitive = true
}

variable "secret_key" {
  type = string
  sensitive = true
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
  default = "t2.micro"
}

variable "ssh_user" {
  type = string
  default = "ec2-user"
}

variable "public_key_path" {
  type = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "ip" {
  description = "IP publique en CIDR"
  type = string
}