resource "aws_lb_target_group" "this" {
  for_each = {
    web = 80
    app = 3200
  }

  name     = "${each.key}-tg"
  vpc_id   = var.vpc_id
  protocol = "HTTP"
  port     = each.value

  health_check {
    protocol            = "HTTP"
    path                = "/health"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 3
    unhealthy_threshold = 2
    timeout             = 5
  }

  tags = {
    Name = "${each.key}-tg"
  }
}

resource "aws_lb_target_group_attachment" "web" {
  count            = length(var.instance_ids.web)
  target_group_arn = aws_lb_target_group.this["web"].arn
  target_id        = var.instance_ids.web[count.index]
}

resource "aws_lb_target_group_attachment" "app" {
  count            = length(var.instance_ids.app)
  target_group_arn = aws_lb_target_group.this["app"].arn
  target_id        = var.instance_ids.app[count.index]
}

resource "aws_lb" "web" {
  name               = "web-alb"
  internal           = false
  load_balancer_type = "application"
  subnets            = var.web-alb.subnet_ids
  security_groups    = [var.web-alb.sg-id]


  tags = {
    Name = "web-alb"
  }
}

resource "aws_lb_listener" "web" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this["web"].arn
  }
}

resource "aws_lb" "app" {
  name               = "app-alb"
  internal           = true
  load_balancer_type = "application"
  subnets            = var.app-alb.subnet_ids
  security_groups    = [var.app-alb.sg-id]


  tags = {
    Name = "app-alb"
  }
}

resource "aws_lb_listener" "app" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this["app"].arn
  }
}
