output "id" {
  value = aws_vpc.this.id
}

output "subnet_ids" {
  value = {
    public  = aws_subnet.public[*].id
    private = aws_subnet.private[*].id
  }
}

locals {
  layers    = ["web", "app", "db"]
  db_index  = index(local.layers, "db")
  web_index = index(local.layers, "web")
  app_index = index(local.layers, "app")
}

output "db-subnet_ids" {
  value = slice(aws_subnet.private[*].id, length(var.azs) * local.db_index, length(var.azs) * (local.db_index + 1))
}

output "web-subnet_ids" {
  value = slice(aws_subnet.private[*].id, length(var.azs) * local.web_index, length(var.azs) * (local.web_index + 1))
}

output "app-subnet_ids" {
  value = slice(aws_subnet.private[*].id, length(var.azs) * local.app_index, length(var.azs) * (local.app_index + 1))
}