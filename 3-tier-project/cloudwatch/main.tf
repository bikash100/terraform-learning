resource "aws_cloudwatch_log_group" "backend" {
  name              = "codebuild-logs-backend"
  retention_in_days = 3
}

resource "aws_cloudwatch_log_group" "frontend" {
  name              = "codebuild-logs-frontend"
  retention_in_days = 3
}
