output "vpc_id" {
  description = "Lab VPC ID"
  value       = module.network.vpc_id
}

output "servers" {
  description = "Instance IDs and IP addresses for evidence correlation"
  value       = module.instances.servers
}
