# Latest Ubuntu 24.04 image published by Canonical
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "this" {
  key_name   = "${var.name_prefix}-key"
  public_key = file(pathexpand(var.public_key_path))
  tags       = var.tags
}

resource "aws_instance" "this" {
  for_each = var.servers

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_ids[each.value]]
  key_name               = aws_key_pair.this.key_name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags        = merge(var.tags, { Name = "${var.name_prefix}-${each.key}", Role = each.value })
  volume_tags = merge(var.tags, { Name = "${var.name_prefix}-${each.key}-root" })

  lifecycle {
    ignore_changes = [ami]
  }
}
