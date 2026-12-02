terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.region
  access_key = var.access_key
  secret_key = var.secret_key
}

locals {
  dash = replace(var.name, "_", "-")
}

data "aws_vpc" "lab" {
  filter {
    name = "tag:Name"
    values = ["Lab5-6"]
  }
}

data "aws_subnet" "private_a" {
  vpc_id = data.aws_vpc.lab.id

  filter {
    name = "tag:Name"
    values = ["${var.name}_Private"]
  }
}

resource "aws_subnet" "private_b" {
  vpc_id = data.aws_vpc.lab.id
  cidr_block = cidrsubnet(data.aws_vpc.lab.cidr_block, 8, 115)
  availability_zone = "${var.region}b"
}

resource "aws_db_subnet_group" "rds" {
  subnet_ids = [data.aws_subnet.private_a.id, aws_subnet.private_b.id]
}

resource "aws_security_group" "rds" {
  name = "${var.name}_rds"
  description = "PostgreSQL depuis le bastion uniquement"
  vpc_id = data.aws_vpc.lab.id
}

resource "aws_vpc_security_group_ingress_rule" "postgres" {
  count = var.bastion_sg_id == null ? 0 : 1

  security_group_id = aws_security_group.rds.id
  referenced_security_group_id = var.bastion_sg_id
  ip_protocol = "tcp"
  from_port = 5432
  to_port = 5432
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "aws_db_instance" "db" {
  identifier        = "${local.dash}-labdb"
  engine            = "postgres"
  engine_version    = var.engine_version
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_encrypted = true

  db_name  = "labdb"
  username = "labadmin"
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  skip_final_snapshot = true
}

resource "aws_ssm_parameter" "host" {
  name  = "/lab6/db/${var.name}/host"
  type  = "String"
  value = aws_db_instance.db.address
}

resource "aws_ssm_parameter" "port" {
  name  = "/lab6/db/${var.name}/port"
  type  = "String"
  value = aws_db_instance.db.port
}

resource "aws_ssm_parameter" "dbname" {
  name  = "/lab6/db/${var.name}/dbname"
  type  = "String"
  value = aws_db_instance.db.db_name
}

resource "aws_ssm_parameter" "username" {
  name  = "/lab6/db/${var.name}/username"
  type  = "String"
  value = aws_db_instance.db.username
}

resource "aws_ssm_parameter" "password" {
  name  = "/lab6/db/${var.name}/password"
  type  = "SecureString"
  value = random_password.db.result
}
