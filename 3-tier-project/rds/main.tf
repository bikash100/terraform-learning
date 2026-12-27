resource "aws_db_subnet_group" "this" {
  name       = "mysql_subnet_group"
  subnet_ids = var.subnet_ids
}

resource "aws_db_instance" "mysql" {
  identifier     = "mysql-db"
  engine         = "mysql"
  engine_version = "8.4.13"
  instance_class = "db.t3.micro"

  storage_type      = "gp3"
  allocated_storage = 20

  backup_retention_period = 0

  username = var.username
  password = var.password

  vpc_security_group_ids = [var.sg-id]
  db_subnet_group_name   = aws_db_subnet_group.this.name

  publicly_accessible = false
  multi_az            = false
  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name = "mysql-instance"
  }
}
