output "asg_name" {
  value = aws_autoscaling_group.vm.name
}

output "public_ips" {
  value = data.aws_instances.vm.public_ips
}
