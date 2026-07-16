output "key_name" {
  value       = aws_key_pair.deployer.key_name
  description = "Name of the created key pair"
}

output "front_sg_id" {
  value       = aws_security_group.front.id
  description = "Security group ID for Front"
}

output "back_sg_id" {
  value       = aws_security_group.back.id
  description = "Security group ID for Back"
}

output "db_sg_id" {
  value       = aws_security_group.db.id
  description = "Security group ID for DB"
}
