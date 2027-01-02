variable "log_retention_period" {
  description = "for how long (days) do you want to keep the logs"
  type        = number
  default     = 0
}

variable "log_groups" {
  type = list(string)
}

variable "skip_destroy" {
  type    = bool
  default = false
}