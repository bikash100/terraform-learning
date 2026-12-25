terraform {
  backend "s3" {
    bucket = "terraform-state-bkts"
    key    = "terraform.tfstate"
    region = "ap-south-1"

    encrypt      = true
    use_lockfile = true
  }
}
