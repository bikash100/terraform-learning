
variable "instance-type" {
  type = string
}

variable "ami" {
  type = string
}

variable "ec2-subnet-id" {
  type = string
}

variable "instance-sg" {
  type = list(string)
}

variable "key-name" {
  type = string
}

variable "vpc-id" {
  type = string
}

variable "root-vol-type" {
  type = string
}

variable "root-vol-size" {
  type = string
}

variable "alb-subnet-ids" {
  type = list(string)
}

variable "alb-sg-ids" {
  type = list(string)
}

variable "user-data" {
  type    = string
  default = ""
}
