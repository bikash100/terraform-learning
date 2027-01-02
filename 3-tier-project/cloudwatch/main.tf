resource "aws_cloudwatch_log_group" "codebuild" {
  for_each = toset(var.log_groups)

  name              = "codebuild-logs-${each.value}"
  retention_in_days = var.log_retention_period
  skip_destroy      = var.skip_destroy
}
