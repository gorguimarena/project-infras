variable "region" {
  type        = string
  description = "AWS region"
}

variable "project_name" {
  type        = string
  description = "Project name used as prefix for resource tags"
}

variable "availability_zone" {
  type        = string
  description = "AZ for public and private subnets"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR of the VPC"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR of the public subnet (Front)"
}

variable "private_subnet_cidr" {
  type        = string
  description = "CIDR of the private subnet (Back + DB)"
}

variable "admin_cidr" {
  type        = string
  description = "Your public IP in CIDR form for SSH to Front, e.g. 1.2.3.4/32"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type (free tier: t2.micro or t3.micro)"
}

variable "ami_name_filter" {
  type        = string
  description = "AMI name filter for Ubuntu"
}

variable "ami_owner" {
  type        = string
  description = "AMI owner (Canonical: 099720109477)"
}

variable "key_name" {
  type        = string
  description = "Name of the SSH key pair in AWS"
}

variable "public_key_path" {
  type        = string
  description = "Path to the local SSH public key file"
}

variable "front_http_port" {
  type        = number
  description = "HTTP port on Front (Nginx)"
  default     = 80
}

variable "front_https_port" {
  type        = number
  description = "HTTPS port on Front (Nginx / Certbot)"
  default     = 443
}

variable "back_app_port" {
  type        = number
  description = "API port on Back (reachable from Front only)"
  default     = 3000
}

variable "db_port" {
  type        = number
  description = "Database port (reachable from Back only)"
  default     = 5432
}

variable "grafana_port" {
  type        = number
  description = "Grafana port on Front (admin_cidr only)"
  default     = 3001
}

variable "prometheus_port" {
  type        = number
  description = "Prometheus port on Front (admin_cidr only)"
  default     = 9090
}

variable "enable_front_eip" {
  type        = bool
  description = "Allocate Elastic IP on Front (optional, billed)"
  default     = false
}
