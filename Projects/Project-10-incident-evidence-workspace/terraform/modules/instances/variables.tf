variable "name_prefix" {
  type = string
}

variable "servers" {
  type = map(string)
}

variable "instance_type" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_ids" {
  type = map(string)
}

variable "public_key_path" {
  type = string
}

variable "tags" {
  type = map(string)
}
