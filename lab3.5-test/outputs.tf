output "public_ip" {
  value = module.instance.public_ip
}

output "public_dns" {
  value = module.instance.public_dns
}

output "ssh_command" {
  value = "ssh ${var.ssh_user}@${module.instance.public_ip}"
}
