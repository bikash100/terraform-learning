locals {
  names = var.cicd_config[*].name
}

resource "aws_codebuild_project" "this" {
  count = length(var.cicd_config)

  name         = "${local.names[count.index]}-build"
  service_role = var.codebuild_role_arn

  source {
    type      = "CODEPIPELINE"
    buildspec = var.cicd_config[count.index].buildspec
  }

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:7.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
  }

  logs_config {
    cloudwatch_logs {
      group_name  = var.cicd_config[count.index].cw_log_group
      stream_name = local.names[count.index]
    }
  }
}
