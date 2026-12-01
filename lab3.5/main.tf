terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

data "aws_ami" "vm" {
  most_recent = true
  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

data "aws_subnet" "vm" {
  vpc_id = var.vpc_id
  availability_zone = var.availability_zone
}

resource "aws_key_pair" "ssh" {
  key_name   = "${var.name}-key"
  public_key = file(pathexpand(var.public_key_path))
}

resource "aws_security_group" "ssh" {
  name = "${var.name}-ssh"
  description = "SSH depuis mon IP"
  vpc_id = var.vpc_id

  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [var.ip]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "vm" {
  ami = data.aws_ami.vm.id
  instance_type = var.instance_type
  subnet_id = data.aws_subnet.vm.id
  vpc_security_group_ids = [aws_security_group.ssh.id]
  key_name = aws_key_pair.ssh.key_name
  associate_public_ip_address = true

  tags = {
    Name = var.name
  }
}
