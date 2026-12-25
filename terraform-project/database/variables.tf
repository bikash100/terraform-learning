
variable "db-subnet-ids" {
  description = "private subnet ids where db instance would be placed"
  type        = list(string)
}

variable "db-sg-ids" {
  description = "security groups for database"
  type        = list(string)
}

variable "db-username" {
  type    = string
  default = "admin"
}

variable "db-password" {
  type    = string
  default = "MySecurePassword123!"
}

variable "default-database" {
  type    = string
  default = "mydatabase"
}
