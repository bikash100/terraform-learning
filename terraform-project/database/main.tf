
resource "aws_db_subnet_group" "this" {
  name       = "mysql-subnet-group"
  subnet_ids = var.db-subnet-ids
}

resource "aws_db_instance" "this" {
  identifier        = "my-mysql-db"
  allocated_storage = 20
  storage_type      = "gp3"

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  db_name  = var.default-database
  username = var.db-username
  password = var.db-password

  vpc_security_group_ids = var.db-sg-ids
  db_subnet_group_name   = aws_db_subnet_group.this.name

  publicly_accessible     = false
  multi_az                = false
  skip_final_snapshot     = true
  backup_retention_period = 7
  deletion_protection     = false
}
