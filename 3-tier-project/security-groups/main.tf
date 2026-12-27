resource "aws_security_group" "this" {
  for_each = var.security_group_ingress_rules

  name   = "${each.key}-sg"
  vpc_id = var.vpc_id

  egress {
    description = "Allow all outbound traffic"
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${each.key}-sg"
  }
}

locals {
  ingress_rules = merge([
    for sg_name, rules in var.security_group_ingress_rules : {
      for idx, rule in rules :
      "${sg_name}-${idx}" => {
        target_sg   = sg_name
        description = rule.description
        protocol    = rule.protocol
        from_port   = rule.from_port
        to_port     = rule.to_port
        cidr_blocks = rule.cidr_blocks
        source_sgs  = rule.source_sgs
      }
    }
  ]...)
}

locals {
  expanded_ingress_rules = merge([
    for rule_key, rule in local.ingress_rules : {
      for source in(
        length(rule.source_sgs) > 0
        ? rule.source_sgs
        : rule.cidr_blocks
      ) :
      "${rule_key}-${source}" => {
        target_sg   = rule.target_sg
        description = rule.description
        protocol    = rule.protocol
        from_port   = rule.from_port
        to_port     = rule.to_port
        source_sg   = length(rule.source_sgs) > 0 ? source : null
        cidr        = length(rule.cidr_blocks) > 0 ? source : null
      }
    }
  ]...)
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = local.expanded_ingress_rules

  security_group_id = aws_security_group.this[each.value.target_sg].id

  referenced_security_group_id = each.value.source_sg != null ? aws_security_group.this[each.value.source_sg].id : null

  cidr_ipv4 = each.value.cidr

  description = each.value.description
  ip_protocol = each.value.protocol
  from_port   = each.value.from_port
  to_port     = each.value.to_port
}
