output "public_ip" {
  value = aws_instance.vm.public_ip
}

output "ssh_command" {
  value = "ssh ${var.ssh_user}@${aws_instance.vm.public_ip}"
}