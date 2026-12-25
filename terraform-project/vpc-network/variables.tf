
variable "vpc-name" {
  type    = string
  default = "my-vpc"
}

variable "vpc-region" {
  type        = string
  description = "region in which to launch vpc"
}

variable "pvt-subnet-az" {
  type = string
}

variable "pub-subnet-az" {
  type = list(string)
}

variable "vpc-cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "pvt-subnet-cidr" {
  type    = string
  default = "10.0.16.0/20"
}

variable "pub-subnet-cidr" {
  type    = list(string)
  default = ["10.0.32.0/20", "10.0.48.0/20"]
}
