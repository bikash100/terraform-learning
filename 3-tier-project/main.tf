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

  my_public_ip = "49.43.226.32"
  vpc_id       = module.vpc.id
}

locals {
  server = {
    bastion = {
      count      = 1
      type       = "t3.micro"
      sg-id      = module.security_groups.bastion-sg-id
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
      sg-id      = module.security_groups.web-sg-id
      subnet_ids = module.vpc.subnet_ids.private
    }
    app = {
      count      = 0
      type       = "t3.micro"
      sg-id      = module.security_groups.app-sg-id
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
  count  = 0

  vpc_id = module.vpc.id
  instance_ids = {
    app = module.servers["app"].instance_ids
    web = module.servers["web"].instance_ids
  }
  app-alb = {
    sg-id      = module.security_groups.app-alb-sg-id
    subnet_ids = module.vpc.app-subnet_ids
  }
  web-alb = {
    sg-id      = module.security_groups.web-alb-sg-id
    subnet_ids = module.vpc.subnet_ids.public
  }
}

module "database" {
  source = "./rds"

  username = var.db_username
  password = var.db_password

  subnet_ids = module.vpc.db-subnet_ids
  sg-id      = module.security_groups.rds-sg-id
}
