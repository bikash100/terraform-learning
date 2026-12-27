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

  security_group_ingress_rules = var.security_group_ingress_rules

  my_public_ip = "49.43.226.32"
  vpc_id       = module.vpc.id
}

locals {
  server = {
    bastion = {
      count      = 1
      type       = "t3.micro"
      sg-id      = module.security_groups.id["bastion"]
      subnet_ids = module.vpc.subnet_ids.public
      user_data = templatefile("${path.module}/userdata.sh.tftpl", {
        db_host  = module.database.endpoint
        username = var.db_username
        password = var.db_password
      })
    }
    web = {
      count      = 0
      type       = "t3.micro"
      sg-id      = module.security_groups.id["web"]
      subnet_ids = module.vpc.subnet_ids.private
    }
    app = {
      count      = 0
      type       = "t3.micro"
      sg-id      = module.security_groups.id["app"]
      subnet_ids = module.vpc.subnet_ids.private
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

  volume_size = 10
  volume_type = "gp3"

  sg-id      = each.value.sg-id
  subnet_ids = each.value.subnet_ids
  user_data  = try(each.value.user_data, null)

  name = "${each.key}-server"

  depends_on = [module.database]
}

module "alb" {
  source = "./alb"
  #   count  = 0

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

module "database" {
  source = "./rds"

  username = var.db_username
  password = var.db_password

  subnet_ids = module.vpc.db-subnet_ids
  sg-id      = module.security_groups.id["rds"]
}

module "ssm_param" {
  source      = "./ssm"
  db_host     = module.database.endpoint
  db_password = var.db_password
}

module "iam_roles" {
  source = "./iam"
}

module "cloudwatch" {
  source = "./cloudwatch"
}

module "codepipeline" {
  source = "./codepipeline"

  codebuild_role_arn    = module.iam_roles.codebuild_role_arn
  codedeploy_role_arn   = module.iam_roles.codedeploy_role_arn
  codepipeline_role_arn = module.iam_roles.codepipeline_role_arn

  target_group_names = {
    app = module.alb.target_groups["app"].name
    web = module.alb.target_groups["web"].name
  }
  artifacts_bucket = module.s3_artifacts.artifacts_bucket.bucket
}

module "s3_artifacts" {
  source = "./s3"
}
