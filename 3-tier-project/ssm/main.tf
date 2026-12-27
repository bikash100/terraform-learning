resource "aws_ssm_parameter" "db_hostname" {
  name  = "/nodeapp/db/hostname"
  type  = "String"
  value = var.db_host
}

resource "aws_ssm_parameter" "db_name" {
  name  = "/nodeapp/db/name"
  type  = "String"
  value = var.db_name
}

resource "aws_ssm_parameter" "db_password" {
  name  = "/nodeapp/db/password"
  type  = "SecureString"
  value = var.db_password
}

resource "aws_ssm_parameter" "db_port" {
  name  = "/nodeapp/db/port"
  type  = "String"
  value = var.db_port
}

resource "aws_ssm_parameter" "db_user" {
  name  = "/nodeapp/db/user"
  type  = "String"
  value = var.db_user
}
