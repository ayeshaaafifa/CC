resource "aws_subnet" "public" {
  vpc_id                  = var.vpc_id
  cidr_block              = var.subnet_cidr_block
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true
  tags                    = { Name = "${var.env_prefix}-subnet" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = var.vpc_id
  tags   = { Name = "${var.env_prefix}-igw" }
}

resource "aws_default_route_table" "this" {
  default_route_table_id = var.default_route_table_id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }
  tags = { Name = "${var.env_prefix}-rt" }
}
