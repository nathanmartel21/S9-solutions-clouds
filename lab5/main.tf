terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

resource "aws_lb" "alb" {
  name = "${var.name}-alb"
  internal = false
  load_balancer_type = "application"
  security_groups = [var.security_group_id]
  subnets = var.subnet_ids
}

# Un groupe de VM cibles par application (nginx, tomcat)
resource "aws_lb_target_group" "app" {
  for_each = var.apps

  name = "${var.name}-${each.key}"
  port = 80
  protocol = "HTTP"
  vpc_id = var.vpc_id

  health_check {
    path = "/"
  }
}

# Par défaut : 404 si le chemin n'est ni /nginx ni /tomcat
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port = 80
  protocol = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Utiliser /nginx ou /tomcat"
      status_code  = "404"
    }
  }
}

# Redirige /nginx et /tomcat vers le bon groupe
resource "aws_lb_listener_rule" "app" {
  for_each = var.apps

  listener_arn = aws_lb_listener.http.arn
  priority = each.value

  condition {
    path_pattern {
      values = ["/${each.key}", "/${each.key}/*"]
    }
  }

  action {
    type = "forward"
    target_group_arn = aws_lb_target_group.app[each.key].arn
  }
}
