output "id" {
  description = "ID del security group"
  value       = aws_security_group.this.id
}

output "arn" {
  description = "ARN del security group"
  value       = aws_security_group.this.arn
}

output "name" {
  description = "Nombre del security group"
  value       = aws_security_group.this.name
}
