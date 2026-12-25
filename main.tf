
resource "aws_vpc" "vpc-1" {
  region     = "ap-south-1"
  cidr_block = "10.1.0.0/16"
  tags = {
    Name = "my-vpc"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc-1.id
  tags = {
    Name = "my-igw"
  }
}

resource "aws_subnet" "public-subnet" {
  vpc_id            = aws_vpc.vpc-1.id
  cidr_block        = "10.1.16.0/20"
  availability_zone = "ap-south-1a"
  tags = {
    Name = "my-public-subnet"
  }
}

resource "aws_subnet" "private-subnet" {
  vpc_id            = aws_vpc.vpc-1.id
  cidr_block        = "10.1.32.0/20"
  availability_zone = "ap-south-1b"
  tags = {
    Name = "my-private-subnet"
  }
}

resource "aws_security_group" "web-sg" {
  vpc_id = aws_vpc.vpc-1.id

  ingress {
    description = "Allow all traffic from resources in the same SG"
    self        = true
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  ingress {
    description = "For SSH connection to ec2 instance"
    cidr_blocks = ["49.43.224.215/32"]
    protocol    = "TCP"
    from_port   = 22
    to_port     = 22
  }

  ingress {
    description     = "Traffic from load balancer is allowed"
    security_groups = [aws_security_group.alb-sg.id]
    protocol        = "TCP"
    from_port       = 80
    to_port         = 80
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "web-sg"
  }
}

resource "aws_route_table" "private-rt" {
  vpc_id = aws_vpc.vpc-1.id
  tags = {
    Name = "my-private-rt"
  }
}

resource "aws_route_table_association" "rt-association-2" {
  route_table_id = aws_route_table.private-rt.id
  subnet_id      = aws_subnet.private-subnet.id
}

resource "aws_route_table" "public-rt" {
  vpc_id = aws_vpc.vpc-1.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name = "my-public-rt"
  }
}

resource "aws_route_table_association" "rt-association-1" {
  route_table_id = aws_route_table.public-rt.id
  subnet_id      = aws_subnet.public-subnet.id
}

locals {
  subnets = [aws_subnet.public-subnet.id, aws_subnet.private-subnet.id]
}

resource "aws_instance" "web-server" {
  ami                         = "ami-0960c2f9139091f16"
  instance_type               = "t3.micro"
  count                       = 2
  subnet_id                   = local.subnets[count.index]
  vpc_security_group_ids      = [aws_security_group.web-sg.id]
  key_name                    = "linux-keypair"
  associate_public_ip_address = true

  user_data                   = file("${path.module}/userdata.sh")
  user_data_replace_on_change = true

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "web-server-${count.index}"
  }
}

resource "aws_security_group" "alb-sg" {
  vpc_id = aws_vpc.vpc-1.id

  ingress {
    description = "traffics from same sg are allowed"
    self        = true
    protocol    = "-1"
    to_port     = 0
    from_port   = 0
  }

  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    to_port     = 0
    from_port   = 0
  }

  tags = {
    Name = "alb-sg"
  }
}

resource "aws_lb_target_group" "web-tg" {
  vpc_id   = aws_vpc.vpc-1.id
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
}

resource "aws_lb_target_group_attachment" "web1" {
  target_group_arn = aws_lb_target_group.web-tg.arn
  target_id        = aws_instance.web-server[0].id
  port             = 80
}

resource "aws_lb_target_group_attachment" "web2" {
  target_group_arn = aws_lb_target_group.web-tg.arn
  target_id        = aws_instance.web-server[1].id
  port             = 80
}

resource "aws_lb" "web-alb" {
  name               = "web-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.alb-sg.id]

  subnets = [
    aws_subnet.public-subnet.id,
    aws_subnet.private-subnet.id
  ]

}

resource "aws_lb_listener" "web-listener" {
  load_balancer_arn = aws_lb.web-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web-tg.arn
  }
}
