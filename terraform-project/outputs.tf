
output "ec2_public-ip" {
  value = module.ec2.public-ip
}

output "ec2_keypair" {
  value = module.ec2.key-pair
}
