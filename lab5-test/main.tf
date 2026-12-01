terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
  access_key = var.access_key
  secret_key = var.secret_key
}

locals {
  name = "student_${var.student_x}_${var.student_y}"
}

# VPC existant, trouvé par son nom
data "aws_vpc" "lab" {
  filter {
    name = "tag:Name"
    values = [var.vpc_name]
  }
}

# Internet Gateway existante du VPC
data "aws_internet_gateway" "lab" {
  filter {
    name = "attachment.vpc-id"
    values = [data.aws_vpc.lab.id]
  }
}

# ---------- Subnets ----------

resource "aws_subnet" "private" {
  vpc_id = data.aws_vpc.lab.id
  cidr_block = cidrsubnet(data.aws_vpc.lab.cidr_block, 8, var.student_x)
  availability_zone = "${var.region}a"

  tags = {
    Name = "${local.name}_Private"
  }
}

resource "aws_subnet" "public" {
  for_each = {
    a = var.student_y
    b = 100 + var.student_y
  }

  vpc_id = data.aws_vpc.lab.id
  cidr_block = cidrsubnet(data.aws_vpc.lab.cidr_block, 8, each.value)
  availability_zone = "${var.region}${each.key}"
  map_public_ip_on_launch = true

  tags = {
    Name = "${local.name}_Public_${each.key}"
  }
}

# Route vers Internet pour les subnets publics
resource "aws_route_table" "public" {
  vpc_id = data.aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = data.aws_internet_gateway.lab.id
  }

  tags = {
    Name = "${local.name}_Public"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id = each.value.id
  route_table_id = aws_route_table.public.id
}

# ---------- Security groups ----------

resource "aws_security_group" "public" {
  name = "${local.name}_public"
  description = "HTTP et HTTPS depuis Internet"
  vpc_id = data.aws_vpc.lab.id

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "public"
  }
}

resource "aws_security_group" "internal" {
  name = "${local.name}_internal"
  description = "HTTP et HTTPS depuis le security group public uniquement"
  vpc_id = data.aws_vpc.lab.id

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "internal"
  }
}

# ---------- Load balancer ----------

module "alb" {
  source = "../lab5"

  name = replace(local.name, "_", "-")
  vpc_id = data.aws_vpc.lab.id
  subnet_ids = [for s in aws_subnet.public : s.id]
  security_group_id = aws_security_group.public.id
  depends_on = [aws_route_table_association.public]
}
