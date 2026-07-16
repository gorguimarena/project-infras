output "front_public_ip" {
  value       = module.ec2.front_public_ip
  description = "Public IP of the Front instance"
}

output "back_private_ip" {
  value       = module.ec2.back_private_ip
  description = "Private IP of the Back instance"
}

output "db_private_ip" {
  value       = module.ec2.db_private_ip
  description = "Private IP of the DB instance"
}

output "front_private_ip" {
  value       = module.ec2.front_private_ip
  description = "Private IP of the Front instance"
}

output "front_instance_id" {
  value       = module.ec2.front_instance_id
  description = "ID of the Front EC2 instance"
}

output "back_instance_id" {
  value       = module.ec2.back_instance_id
  description = "ID of the Back EC2 instance"
}

output "db_instance_id" {
  value       = module.ec2.db_instance_id
  description = "ID of the DB EC2 instance"
}

output "vpc_id" {
  value       = module.network.vpc_id
  description = "ID of the VPC"
}

output "ubuntu_ami_id" {
  value       = module.ec2.ubuntu_ami_id
  description = "Ubuntu AMI ID used for all instances"
}

output "ssh_hint" {
  value       = "ssh -i id_rsa_ansible ubuntu@${module.ec2.front_public_ip}"
  description = "SSH command to reach Front (bastion)"
}
