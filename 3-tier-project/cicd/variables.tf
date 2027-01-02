variable "codebuild_role_arn" {
  type = string
}

variable "codedeploy_role_arn" {
  type = string
}

variable "codepipeline_role_arn" {
  type = string
}

variable "deployment_config_name" {
  type    = string
  default = "CodeDeployDefault.OneAtATime"
}

variable "artifacts_bucket" {
  type = string
}

variable "github_repo" {
  description = "full github repository id"
  type        = string
  default     = "ReyazShaik/aws-cicd-react-node-mysql-app"
}

variable "github_connection_arn" {
  type = string
}

variable "github_branch" {
  description = "name of the github branch to build"
  type        = string
  default     = "main"
}

variable "cicd_config" {
  type = list(
    object({
      name         = string
      buildspec    = string
      target_group = string
      cw_log_group = string
      tag          = tuple([string, string])
    })
  )
  description = "list of cicd configurations"
}
