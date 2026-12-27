output "web-alb-sg-id" {
  value = aws_security_group.web-alb.id
}

output "app-alb-sg-id" {
  value = aws_security_group.app-alb.id
}

output "web-sg-id" {
  value = aws_security_group.web.id
}

output "app-sg-id" {
  value = aws_security_group.app.id
}

output "rds-sg-id" {
  value = aws_security_group.rds.id
}

output "bastion-sg-id" {
  value = aws_security_group.bastion.id
}