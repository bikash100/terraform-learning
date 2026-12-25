
module "vpc" {
  source = "./vpc-network"

  vpc-cidr        = "10.1.0.0/16"
  vpc-region      = "ap-south-1"
  pub-subnet-az   = ["ap-south-1a", "ap-south-1b"]
  pub-subnet-cidr = ["10.1.16.0/20", "10.1.32.0/20"]
  pvt-subnet-az   = "ap-south-1c"
  pvt-subnet-cidr = "10.1.48.0/20"
}

module "ec2" {
  source = "./ec2-instance"

  key-name      = "linux-keypair"
  instance-type = "t3.micro"
  ec2-subnet-id = module.vpc.pub-subnet-ids[0]
  instance-sg   = [module.vpc.web-sg-id]
  ami           = "ami-0c471f8bbadcf708b"
  root-vol-type = "gp3"
  root-vol-size = "10"
  user-data     = file("${path.module}/userdata.sh")

  vpc-id         = module.vpc.vpc_id
  alb-subnet-ids = module.vpc.pub-subnet-ids
  alb-sg-ids     = [module.vpc.alb-sg-id]
}

module "r53" {
  source = "./route53"

  r53-zone-id  = data.aws_route53_zone.existing.zone_id
  domain-name  = "app.bikashaws.in"
  alb-dns-name = module.ec2.alb-dns-name
  alb-zone-id  = module.ec2.alb-zone-id
}

/* module "db" {
  source = "./database"

  db-sg-ids     = [module.vpc.db-sg-id]
  db-subnet-ids = [module.vpc.pvt-subnet-id, module.vpc.pub-subnet-ids[0]]
} */
