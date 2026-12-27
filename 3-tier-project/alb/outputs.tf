output "web-alb-dns" {
  value = aws_lb.web.dns_name
}

output "app-alb-dns" {
  value = aws_lb.app.dns_name
}

output "target_groups" {
  value = aws_lb_target_group.this
}