output "workspace" {
  value = terraform.workspace
}

output "asg_name" {
  value = module.asg.asg_name
}

output "public_ips" {
  value = module.asg.public_ips
}

output "ssh_commands" {
  value = [for ip in module.asg.public_ips : "ssh ${var.ssh_user}@${ip}"]
}
