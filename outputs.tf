
output "web-server_public-ip" {
  value = aws_instance.web-server[*].public_ip
}

output "load_balancer_dns" {
  value = aws_lb.web-alb.dns_name
}
