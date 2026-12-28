resource "aws_instance" "this" {
  instance_type = var.instance_type
  ami           = var.ami_id
  key_name      = var.keypair_name
  count         = var.instance_count

  subnet_id              = var.subnet_ids[count.index]
  vpc_security_group_ids = [var.sg-id]
  iam_instance_profile   = var.instance_profile_name

  user_data                   = var.user_data
  user_data_replace_on_change = true

  root_block_device {
    volume_size = var.volume_size
    volume_type = var.volume_type
    tags        = {}
  }

  tags = merge(
    {
      Name = "${var.name}${var.instance_count > 1 ? "-${count.index + 1}" : ""}"
    },
    var.tags
  )
}

