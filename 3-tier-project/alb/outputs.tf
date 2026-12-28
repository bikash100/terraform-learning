output "web-alb-dns" {
  value = aws_lb.web.dns_name
}

output "web-alb-zoneId" {
  value = aws_lb.web.zone_id
}

output "app-alb-dns" {
  value = aws_lb.app.dns_name
}

output "target_groups" {
  value = aws_lb_target_group.this
}