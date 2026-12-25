
resource "aws_vpc" "this" {
  region     = var.vpc-region
  cidr_block = var.vpc-cidr

  tags = {
    Name = var.vpc-name
  }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags = {
    Name = "my-igw"
  }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.pvt-subnet-cidr
  availability_zone = var.pvt-subnet-az

  tags = {
    Name = "private-subnet"
  }
}

resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.pub-subnet-cidr[count.index]
  availability_zone       = var.pub-subnet-az[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-${count.index}"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = {
    Name = "public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "private-rt"
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "alb-sg" {
  vpc_id = aws_vpc.this.id

  ingress {
    description = "traffic from same sg"
    self        = true
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  ingress {
    description = "traffic from public internet"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "tcp"
    to_port     = 80
    from_port   = 80
  }

  egress {
    description = "allow all outgoing traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "alb-sg"
  }
}

resource "aws_security_group" "web-sg" {
  vpc_id = aws_vpc.this.id

  ingress {
    description = "allow traffic from same sg"
    self        = true
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  ingress {
    description     = "traffic from load balancer"
    security_groups = [aws_security_group.alb-sg.id]
    protocol        = "-1"
    from_port       = 0
    to_port         = 0
  }

  egress {
    description = "allow all outgoing traffic"
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  tags = {
    Name = "web-sg"
  }
}

resource "aws_security_group" "db-sg" {
  vpc_id = aws_vpc.this.id

  ingress {
    description = "traffic from same sg"
    self        = true
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
  }

  ingress {
    description     = "traffic from web application"
    security_groups = [aws_security_group.web-sg.id]
    protocol        = "tcp"
    to_port         = 3306
    from_port       = 3306
  }

  tags = {
    Name = "db-sg"
  }
}

