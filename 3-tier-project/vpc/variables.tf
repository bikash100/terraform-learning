variable "region" {
  description = "region in which to create the vpc"
  type        = string
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  description = "availability zones"
  type        = list(string)
}

variable "public_subnet_count" {
  description = "number of public subnets to create inside vpc"
  type        = number
}

variable "private_subnet_count" {
  description = "number of private subnets to create inside vpc"
  type        = number
}

variable "subnet_newbits" {
  description = "newbits determines the prefix length of subnet cidr"
  type        = number
  default     = 4
}

variable "enable_nat_gateway" {
  description = "whether to create nat gateway"
  type        = bool
  default     = true
}
