variable "vpc_cidr" {
  type        = string
  description = "CIDR block of the VPC"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block of the public subnet (Front)"
}

variable "private_subnet_cidr" {
  type        = string
  description = "CIDR block of the private subnet (Back + DB)"
}

variable "availability_zone" {
  type        = string
  description = "Availability zone for both subnets"
}

variable "project_name" {
  type        = string
  description = "Prefix used for resource Name tags"
}
