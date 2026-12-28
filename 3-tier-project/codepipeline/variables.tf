variable "codebuild_role_arn" {
  type = string
}

variable "codedeploy_role_arn" {
  type = string
}

variable "codepipeline_role_arn" {
  type = string
}

variable "target_group_names" {
  type = object({
    app = string
    web = string
  })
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
