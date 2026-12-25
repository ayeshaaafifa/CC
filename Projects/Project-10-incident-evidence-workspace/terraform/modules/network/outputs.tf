output "vpc_id" {
  value = aws_vpc.this.id
}

output "subnet_id" {
  value      = aws_subnet.public.id
  depends_on = [aws_route_table_association.public]
}

output "security_group_ids" {
  value = {
    app       = aws_security_group.app.id
    collector = aws_security_group.collector.id
  }
}
