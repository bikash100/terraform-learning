
variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "instance type of ec2"
}

variable "ami_id" {
  type        = string
  default     = ""
  description = "id of ec2 instance"
}
