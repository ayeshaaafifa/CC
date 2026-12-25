variable "aws_region" {
  description = "AWS region"
  type        = string
}
variable "availability_zone" {
  description = "Subnet availability zone"
  type        = string
}
variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI"
  type        = string
}
variable "vpc_cidr_block" {
  description = "VPC CIDR"
  type        = string
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "Invalid VPC CIDR."
  }
}
variable "subnet_cidr_block" {
  description = "Subnet CIDR inside the VPC"
  type        = string
  validation {
    condition = (
      can(cidrhost(var.subnet_cidr_block, 0)) &&
      tonumber(split("/", var.subnet_cidr_block)[1]) >= tonumber(split("/", var.vpc_cidr_block)[1]) &&
      cidrhost("${split("/", var.subnet_cidr_block)[0]}/${split("/", var.vpc_cidr_block)[1]}", 0) == cidrhost(var.vpc_cidr_block, 0)
    )
    error_message = "Subnet CIDR must be valid and inside the VPC CIDR."
  }
}
variable "env_prefix" {
  description = "Name prefix"
  type        = string
}
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}
variable "public_key" {
  description = "Path to SSH public key"
  type        = string
}
variable "backend_servers" {
  description = "Three Apache backends"
  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  validation {
    condition     = length(var.backend_servers) == 3 && toset([for s in var.backend_servers : s.name]) == toset(["web-1", "web-2", "web-3"])
    error_message = "Need web-1, web-2 and web-3."
  }
}
