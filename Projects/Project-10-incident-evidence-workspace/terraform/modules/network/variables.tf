variable "name_prefix" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "subnet_cidr" {
  type = string
}

variable "az" {
  type = string
}

variable "admin_cidrs" {
  type = list(string)
}

variable "tags" {
  type = map(string)
}
