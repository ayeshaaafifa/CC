output "servers" {
  value = {
    for name, s in aws_instance.this : name => {
      instance_id = s.id
      role        = s.tags["Role"]
      public_ip   = s.public_ip
      private_ip  = s.private_ip
    }
  }
}
