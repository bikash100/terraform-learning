variable "sg-id" {
  type = string
}

variable "instance_count" {
  type = number
}

variable "instance_type" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "keypair_name" {
  type = string
}

variable "volume_type" {
  type = string
}

variable "volume_size" {
  type = number
}

variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "user_data" {
  type    = string
  default = null
}

variable "tags" {
  type = map(string)
}

variable "instance_profile_name" {
  type = string
}