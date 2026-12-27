variable "vpc_id" {
  type = string
}

variable "my_public_ip" {
  type = string
}

variable "security_group_ingress_rules" {
  description = "Security group configurations"

  type = map(list(object({
    description = string
    protocol    = string
    from_port   = number
    to_port     = number
    cidr_blocks = optional(list(string), [])
    source_sgs  = optional(list(string), [])
  })))
}
