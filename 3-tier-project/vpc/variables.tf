variable "region" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  description = "availability zones"
  type        = list(string)
}

variable "public_subnet_count" {
  type = number
}

variable "private_subnet_count" {
  type = number
}

variable "subnet_newbits" {
  description = "newbits determines the prefix length of subnet cidr"
  type        = number
  default     = 4
}
