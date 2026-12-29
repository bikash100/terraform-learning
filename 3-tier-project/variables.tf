variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "rds_master_user" {
  type    = string
  default = "admin"
}

variable "rds_master_password" {
  type      = string
  sensitive = true
  default   = "root123456"
}

variable "security_group_ingress_rules" {
  description = "Security group configurations"

  type = map(list(
    object({
      description = string
      protocol    = string
      from_port   = number
      to_port     = number
      cidr_blocks = optional(list(string), [])
      source_sgs  = optional(list(string), [])
    })
  ))
}

variable "domain_name" {
  type = string
}
