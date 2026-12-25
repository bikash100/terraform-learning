
data "aws_route53_zone" "existing" {
  name         = "bikashaws.in"
  private_zone = false
}
