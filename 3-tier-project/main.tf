module "vpc" {
  source = "./vpc"

  region   = "ap-south-1"
  vpc_cidr = "10.1.0.0/16"
  azs      = ["ap-south-1a", "ap-south-1b"]

  public_subnet_count  = 2
  private_subnet_count = 6
}

module "security_groups" {
  source = "./security-groups"

  vpc_id = module.vpc.id

  security_group_ingress_rules = var.security_group_ingress_rules
}

locals {
  server = {
    bastion = {
      count      = 1
      type       = "t3.micro"
      sg-id      = module.security_groups.id["bastion"]
      subnet_ids = module.vpc.subnet_ids.public
      user_data = templatefile("${path.module}/bastion-userdata.sh.tftpl",
        {
          db_host     = module.database.endpoint
          username    = var.rds_master_user
          password    = var.rds_master_password
          db_name     = var.db_name
          db_user     = var.db_username
          db_password = var.db_password
        }
      )
    }
    web = {
      count      = 2
      type       = "c7i-flex.large"
      sg-id      = module.security_groups.id["web"]
      subnet_ids = module.vpc.subnet_ids.private
      tags = {
        Tier = "web"
      }
      user_data = templatefile("${path.module}/web-tier-userdata.sh.tftpl",
        {
          app_alb_url = module.alb.app-alb-dns
          domain_name = var.domain_name
        }
      )
    }
    app = {
      count      = 2
      type       = "c7i-flex.large"
      sg-id      = module.security_groups.id["app"]
      subnet_ids = module.vpc.subnet_ids.private
      tags = {
        Tier = "app"
      }
      user_data = file("${path.module}/app-tier-userdata.sh")
    }
  }
}

module "servers" {
  source = "./ec2"

  for_each = local.server

  instance_type  = each.value.type
  ami_id         = "ami-0c471f8bbadcf708b"
  keypair_name   = "linux-keypair"
  instance_count = each.value.count

  volume_size = 20
  volume_type = "gp3"

  sg-id      = each.value.sg-id
  subnet_ids = each.value.subnet_ids
  user_data  = try(each.value.user_data, null)

  instance_profile_name = module.iam_roles.ec2_profile_name

  name = "${each.key}-server"
  tags = try(each.value.tags, {})

  depends_on = [module.database]
}

module "alb" {
  source = "./alb"

  vpc_id = module.vpc.id
  instance_ids = {
    app = module.servers["app"].instance_ids
    web = module.servers["web"].instance_ids
  }
  app-alb = {
    sg-id      = module.security_groups.id["app-alb"]
    subnet_ids = module.vpc.app-subnet_ids
  }
  web-alb = {
    sg-id      = module.security_groups.id["web-alb"]
    subnet_ids = module.vpc.subnet_ids.public
  }
}

module "r53" {
  source = "./route53"

  alb-dns-name = module.alb.web-alb-dns
  alb-zone-id  = module.alb.web-alb-zoneId
  r53-zone-id  = data.aws_route53_zone.existing.zone_id
  domain-name  = var.domain_name
}

module "database" {
  source = "./rds"

  username = var.rds_master_user
  password = var.rds_master_password

  subnet_ids = module.vpc.db-subnet_ids
  sg-id      = module.security_groups.id["rds"]
}

module "ssm_param" {
  source = "./ssm"

  db_name     = var.db_name
  db_host     = module.database.endpoint
  db_user     = var.db_username
  db_password = var.db_password
}

module "iam_roles" {
  source = "./iam"
}

module "cloudwatch" {
  source = "./cloudwatch"

  log_groups           = ["app", "web"]
  log_retention_period = 3
  skip_destroy         = true
}

resource "aws_codestarconnections_connection" "github" {
  name          = "githubconnection"
  provider_type = "GitHub"
}

module "cicd" {
  source = "./cicd"

  codebuild_role_arn    = module.iam_roles.codebuild_role_arn
  codedeploy_role_arn   = module.iam_roles.codedeploy_role_arn
  codepipeline_role_arn = module.iam_roles.codepipeline_role_arn

  cicd_config = [
    {
      name         = "frontend"
      buildspec    = "frontend/buildspec.yml"
      target_group = module.alb.target_groups["web"].name
      tag          = ["Tier", "web"]
      cw_log_group = module.cloudwatch.log_groups["web"].name
    },
    {
      name         = "backend"
      buildspec    = "backend/buildspec.yml"
      target_group = module.alb.target_groups["app"].name
      tag          = ["Tier", "app"]
      cw_log_group = module.cloudwatch.log_groups["app"].name
    }
  ]

  artifacts_bucket      = module.s3_artifacts.artifacts_bucket.bucket
  github_repo           = "bikash100/aws-cicd-react-node-mysql-app"
  github_connection_arn = aws_codestarconnections_connection.github.arn

  depends_on = [module.servers]
}

module "s3_artifacts" {
  source = "./s3"

  bucket_name = "3-tier-project-codebuild-artifacts-f7ehis"
}
