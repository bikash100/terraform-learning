
resource "aws_instance" "this" {
  ami                    = var.ami
  instance_type          = var.instance-type
  key_name               = var.key-name
  subnet_id              = var.ec2-subnet-id
  vpc_security_group_ids = var.instance-sg

  user_data                   = var.user-data
  user_data_replace_on_change = true

  root_block_device {
    volume_type = var.root-vol-type
    volume_size = var.root-vol-size
    encrypted   = true
    tags        = {}
  }

  tags = {
    Name = "my-ec2"
  }
}

resource "aws_lb_target_group" "this" {
  name     = "my-tg"
  vpc_id   = var.vpc-id
  protocol = "HTTP"
  port     = 80

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 3
    unhealthy_threshold = 2
  }

  tags = {}
}

resource "aws_lb_target_group_attachment" "this" {
  target_group_arn = aws_lb_target_group.this.arn
  target_id        = aws_instance.this.id
  port             = 80
}

resource "aws_lb" "this" {
  name               = "web-alb"
  load_balancer_type = "application"
  internal           = false
  subnets            = var.alb-subnet-ids
  security_groups    = var.alb-sg-ids

  tags = {}
}

resource "aws_lb_listener" "this" {
  load_balancer_arn = aws_lb.this.arn
  protocol          = "HTTP"
  port              = 80

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }

  tags = {}
}

