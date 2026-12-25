variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1"
}

variable "case_id" {
  description = "Incident case ID, for example CASE-2026-001"
  type        = string

  validation {
    condition     = can(regex("^CASE-[0-9]{4}-[0-9]{3}$", var.case_id))
    error_message = "case_id must look like CASE-2026-001."
  }
}

variable "admin_cidrs" {
  description = "Administrator public IPv4 addresses in /32 form"
  type        = list(string)

  validation {
    condition = length(var.admin_cidrs) > 0 && alltrue([
      for c in var.admin_cidrs : can(cidrhost(c, 0)) && endswith(c, "/32")
    ])
    error_message = "Every admin CIDR must be a valid IPv4 /32 address."
  }
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "lab"
}

variable "owner" {
  description = "Owner tag"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.10.0.0/16"
}

variable "subnet_cidr" {
  description = "Public subnet CIDR block"
  type        = string
  default     = "10.10.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "public_key_path" {
  description = "Path to the SSH public key"
  type        = string
  default     = "~/.ssh/project10.pub"
}
