domain_name = "app.bikashaws.in"

db_name     = "react_node_app"
db_username = "appuser"
db_password = "learnIT02#"

security_group_ingress_rules = {
  web-alb = [
    {
      description = "Allow HTTP traffic from public internet"
      protocol    = "tcp"
      from_port   = 80
      to_port     = 80
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Allow HTTPS traffic from public internet"
      protocol    = "tcp"
      from_port   = 443
      to_port     = 443
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
  app-alb = [
    {
      description = "Allow traffic from web servers"
      protocol    = "tcp"
      from_port   = 80
      to_port     = 80
      source_sgs  = ["web"]
    }
  ]
  bastion = [
    {
      description = "Allow SSH connection"
      protocol    = "tcp"
      from_port   = 22
      to_port     = 22
      cidr_blocks = ["42.32.32.34/32"]
    }
  ]
  web = [
    {
      description = "Allow traffic from web ALB"
      protocol    = "tcp"
      from_port   = 80
      to_port     = 80
      source_sgs  = ["web-alb"]
    }
  ]
  app = [
    {
      description = "Allow traffic from app ALB"
      protocol    = "tcp"
      from_port   = 3200
      to_port     = 3200
      source_sgs  = ["app-alb"]
    }
  ]
  rds = [
    {
      description = "Allow MySQL traffic from app & bastion servers"
      protocol    = "tcp"
      from_port   = 3306
      to_port     = 3306
      source_sgs  = ["app", "bastion"]
    }
  ]
}
