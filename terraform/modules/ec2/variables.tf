variable "project_name" {
  type        = string
  description = "Prefix used for resource Name tags"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type (free tier: t2.micro / t3.micro)"
}

variable "ami_name_filter" {
  type        = string
  description = "AMI name filter for Ubuntu lookup"
}

variable "ami_owner" {
  type        = string
  description = "AMI owner account ID (Canonical for Ubuntu)"
}

variable "key_name" {
  type        = string
  description = "SSH key pair name"
}

variable "public_subnet_id" {
  type        = string
  description = "Public subnet ID for Front"
}

variable "private_subnet_id" {
  type        = string
  description = "Private subnet ID for Back and DB"
}

variable "front_sg_id" {
  type        = string
  description = "Security group ID for Front"
}

variable "back_sg_id" {
  type        = string
  description = "Security group ID for Back"
}

variable "db_sg_id" {
  type        = string
  description = "Security group ID for DB"
}

variable "enable_front_eip" {
  type        = bool
  description = "Allocate and associate an Elastic IP on Front (optional, costs apply)"
  default     = false
}

