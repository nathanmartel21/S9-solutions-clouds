output "dns_name" {
  value = aws_lb.alb.dns_name
}

output "target_group_names" {
  value = { for app, tg in aws_lb_target_group.app : app => tg.name }
}
