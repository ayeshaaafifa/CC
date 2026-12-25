terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  common_tags = {
    Project     = "Project-10"
    CaseID      = var.case_id
    Environment = var.environment
    Owner       = var.owner
  }

  # Role map: one entry per instance
  servers = {
    app1      = "app"
    app2      = "app"
    collector = "collector"
  }
}

module "network" {
  source      = "./modules/network"
  name_prefix = lower(var.case_id)
  vpc_cidr    = var.vpc_cidr
  subnet_cidr = var.subnet_cidr
  az          = "${var.aws_region}a"
  admin_cidrs = var.admin_cidrs
  tags        = local.common_tags
}

module "instances" {
  source             = "./modules/instances"
  name_prefix        = lower(var.case_id)
  servers            = local.servers
  instance_type      = var.instance_type
  subnet_id          = module.network.subnet_id
  security_group_ids = module.network.security_group_ids
  public_key_path    = var.public_key_path
  tags               = local.common_tags
}
