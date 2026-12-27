resource "aws_codebuild_project" "backend" {
  name         = "backend-build"
  service_role = var.codebuild_role_arn

  source {
    type      = "CODEPIPELINE"
    buildspec = "backend/buildspec.yml"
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
      group_name  = "codebuild-logs-backend"
      stream_name = "backend"
    }
  }
}

resource "aws_codebuild_project" "frontend" {
  name         = "frontend-build"
  service_role = var.codebuild_role_arn

  source {
    type      = "CODEPIPELINE"
    buildspec = "frontend/buildspec.yml"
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
      group_name  = "codebuild-logs-frontend"
      stream_name = "frontend"
    }
  }
}
