resource "aws_codedeploy_app" "this" {
  count = length(var.cicd_config)

  name             = "${local.names[count.index]}-deploy"
  compute_platform = "Server"
}

resource "aws_codedeploy_deployment_group" "this" {
  count = length(var.cicd_config)

  app_name              = aws_codedeploy_app.this[count.index].name
  deployment_group_name = "${local.names[count.index]}-Deployment-grp"
  service_role_arn      = var.codedeploy_role_arn

  deployment_config_name = var.deployment_config_name

  #   autoscaling_groups = [
  #     data.aws_autoscaling_group.app.name
  #   ]

  ec2_tag_set {
    ec2_tag_filter {
      type  = "KEY_AND_VALUE"
      key   = var.cicd_config[count.index].tag[0]
      value = var.cicd_config[count.index].tag[1]
    }
  }

  deployment_style {
    deployment_type   = "IN_PLACE"
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
  }

  #   load_balancer_info {
  #     target_group_info {
  #       name = var.target_group_names.app
  #     }
  #   }
}
