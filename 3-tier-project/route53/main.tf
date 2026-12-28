
resource "aws_route53_record" "alb" {
  zone_id = var.r53-zone-id
  name    = var.domain-name
  type    = "A"

  alias {
    name                   = var.alb-dns-name
    zone_id                = var.alb-zone-id
    evaluate_target_health = true
  }
}
