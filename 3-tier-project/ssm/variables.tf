variable "db_host" {
  type = string
}

variable "db_name" {
  type    = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_port" {
  type    = string
  default = "3306"
}

variable "db_user" {
  type    = string
}
