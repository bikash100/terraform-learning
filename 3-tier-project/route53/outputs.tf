
output "r53-record" {
  value = aws_route53_record.alb.name
}
