
output "vpc_id" {
  value = aws_vpc.this.id
}

output "db-sg-id" {
  type  = string
  value = aws_security_group.db-sg.id
}

output "alb-sg-id" {
  value = aws_security_group.alb-sg.id
}

output "web-sg-id" {
  value = aws_security_group.web-sg.id
}

output "pub-subnet-ids" {
  type  = list(string)
  value = aws_subnet.public[*].id
}

output "pvt-subnet-id" {
  type  = string
  value = aws_subnet.private.id
}
