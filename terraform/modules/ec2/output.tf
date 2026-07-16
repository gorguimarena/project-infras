output "ubuntu_ami_id" {
  value       = data.aws_ami.ubuntu.id
  description = "ID of the Ubuntu AMI used"
}

output "ubuntu_ami_name" {
  value       = data.aws_ami.ubuntu.name
  description = "Name of the Ubuntu AMI used"
}

output "front_instance_id" {
  value       = aws_instance.front.id
  description = "ID of the Front EC2 instance"
}

output "front_public_ip" {
  value       = var.enable_front_eip ? aws_eip.front[0].public_ip : aws_instance.front.public_ip
  description = "Public IP of the Front instance (EIP if enabled)"
}

output "front_private_ip" {
  value       = aws_instance.front.private_ip
  description = "Private IP of the Front instance"
}

output "back_instance_id" {
  value       = aws_instance.back.id
  description = "ID of the Back EC2 instance"
}

output "back_private_ip" {
  value       = aws_instance.back.private_ip
  description = "Private IP of the Back instance"
}

output "db_instance_id" {
  value       = aws_instance.db.id
  description = "ID of the DB EC2 instance"
}

output "db_private_ip" {
  value       = aws_instance.db.private_ip
  description = "Private IP of the DB instance"
}
