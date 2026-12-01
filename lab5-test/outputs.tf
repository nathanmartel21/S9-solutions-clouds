output "vpc_cidr" {
  value = data.aws_vpc.lab.cidr_block
}

output "subnets" {
  value = {
    for s in concat([aws_subnet.private], values(aws_subnet.public)) :
    s.tags.Name => "${s.cidr_block} (${s.availability_zone})"
  }
}

output "security_groups" {
  value = [aws_security_group.public.name, aws_security_group.internal.name]
}

output "target_groups" {
  value = module.alb.target_group_names
}

output "alb_url" {
  value = "http://${module.alb.dns_name}"
}
