resource "aws_security_group" "web-alb" {
  vpc_id = var.vpc_id

  ingress {
    description = "allow http traffic from public internet"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
  }

  egress {
    description = "allow all outbound traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "web-alb-sg"
  }
}

resource "aws_security_group" "app-alb" {
  vpc_id = var.vpc_id

  ingress {
    description     = "allow traffic from web servers"
    security_groups = [aws_security_group.web.id]
    protocol        = "tcp"
    from_port       = 80
    to_port         = 80
  }

  egress {
    description = "allow all outbound traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "app-alb-sg"
  }
}

resource "aws_security_group" "bastion" {
  vpc_id = var.vpc_id

  ingress {
    description = "allow ssh connection"
    cidr_blocks = ["${var.my_public_ip}/32"]
    protocol    = "tcp"
    to_port     = 22
    from_port   = 22
  }

  egress {
    description = "allow all outbound traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "bastion-sg"
  }
}

resource "aws_security_group" "web" {
  vpc_id = var.vpc_id

  ingress {
    description     = "allow traffic from web alb"
    security_groups = [aws_security_group.web-alb.id]
    protocol        = "tcp"
    from_port       = 80
    to_port         = 80
  }

  egress {
    description = "allow all outbound traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "web-sg"
  }
}

resource "aws_security_group" "app" {
  vpc_id = var.vpc_id

  ingress {
    description     = "allow traffic from app alb"
    security_groups = [aws_security_group.app-alb.id]
    protocol        = "tcp"
    from_port       = 80
    to_port         = 80
  }

  egress {
    description = "allow all outbound traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "app-sg"
  }
}

resource "aws_security_group" "rds" {
  vpc_id = var.vpc_id

  ingress {
    description     = "allow traffic from app servers and bastion host"
    security_groups = [aws_security_group.app.id, aws_security_group.bastion.id]
    protocol        = "tcp"
    from_port       = 3306
    to_port         = 3306
  }

  egress {
    description = "allow all outbound traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "rds-sg"
  }
}
