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
    name = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

data "aws_subnet" "vm" {
  vpc_id = var.vpc_id
  availability_zone = var.availability_zone
}

resource "aws_key_pair" "ssh" {
  key_name = "${var.name}-key"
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

resource "aws_launch_template" "vm" {
  name = "${var.name}-lt"
  image_id = data.aws_ami.vm.id
  instance_type = var.instance_type
  key_name = aws_key_pair.ssh.key_name

  network_interfaces {
    associate_public_ip_address = true
    security_groups = [aws_security_group.ssh.id]
  }
}

resource "aws_autoscaling_group" "vm" {
  name = "${var.name}-asg"
  min_size = var.min_size
  max_size = var.max_size
  vpc_zone_identifier = [data.aws_subnet.vm.id]

  launch_template {
    id = aws_launch_template.vm.id
    version = aws_launch_template.vm.latest_version
  }

  tag {
    key = "Name"
    value = var.name
    propagate_at_launch = true
  }
}

data "aws_instances" "vm" {
  instance_tags = {
    "aws:autoscaling:groupName" = aws_autoscaling_group.vm.name
  }

  depends_on = [aws_autoscaling_group.vm]
}
