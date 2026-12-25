module "vpc" {
  source = "./vpc"

  region             = "ap-south-1"
  vpc_cidr           = "192.168.0.0/16"
  availability_zones = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

module "security_groups" {
  source       = "./security-groups"
  my_public_ip = "49.43.226.32"

  vpc_id = module.vpc.id
}
