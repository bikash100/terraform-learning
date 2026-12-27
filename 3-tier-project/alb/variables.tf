variable "vpc_id" {
  type = string
}

variable "instance_ids" {
  type = object({
    web = list(string)
    app = list(string)
  })
}

variable "web-alb" {
  type = object({
    sg-id      = string
    subnet_ids = list(string)
  })
}

variable "app-alb" {
  type = object({
    sg-id      = string
    subnet_ids = list(string)
  })
}
