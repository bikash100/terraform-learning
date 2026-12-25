
output "public-ip" {
  value = aws_instance.this.public_ip
}

output "key-pair" {
  value = aws_instance.this.key_name
}

output "alb-dns-name" {
  value = aws_lb.this.dns_name
}

output "alb-zone-id" {
  value = aws_lb.this.zone_id
}
