resource "aws_codedeploy_app" "backend" {
  name             = "backend-deploy"
  compute_platform = "Server"
}

resource "aws_codedeploy_deployment_group" "backend" {
  app_name              = aws_codedeploy_app.backend.name
  deployment_group_name = "backend-Deployment-grp"
  service_role_arn      = var.codedeploy_role_arn

  deployment_config_name = var.deployment_config_name

  #   autoscaling_groups = [
  #     data.aws_autoscaling_group.app.name
  #   ]
  ec2_tag_set {
    ec2_tag_filter {
      key   = "Tier"
      type  = "KEY_AND_VALUE"
      value = "app"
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

resource "aws_codedeploy_app" "frontend" {
  name             = "frontend-deploy"
  compute_platform = "Server"
}

resource "aws_codedeploy_deployment_group" "frontend" {
  app_name              = aws_codedeploy_app.frontend.name
  deployment_group_name = "frontend-Deployment-grp"
  service_role_arn      = var.codedeploy_role_arn

  deployment_config_name = var.deployment_config_name

  #   autoscaling_groups = [
  #     data.aws_autoscaling_group.web.name
  #   ]
  ec2_tag_set {
    ec2_tag_filter {
      key   = "Tier"
      type  = "KEY_AND_VALUE"
      value = "web"
    }
  }

  deployment_style {
    deployment_type   = "IN_PLACE"
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
  }

  #   load_balancer_info {
  #     target_group_info {
  #       name = var.target_group_names.web
  #     }
  #   }
}
