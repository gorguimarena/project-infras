variable "project_name" {
  type        = string
  description = "Prefix used for resource Name tags"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where security groups are created"
}

variable "admin_cidr" {
  type        = string
  description = "CIDR allowed to SSH to the Front instance (your public IP /32)"
}

variable "front_http_port" {
  type        = number
  description = "HTTP port exposed on Front"
}

variable "front_https_port" {
  type        = number
  description = "HTTPS port exposed on Front"
}

variable "back_app_port" {
  type        = number
  description = "Application port on Back (reachable from Front only)"
}

variable "db_port" {
  type        = number
  description = "Database port (reachable from Back only)"
}

variable "grafana_port" {
  type        = number
  description = "Grafana dashboard port on Front (admin only)"
  default     = 3001
}

variable "prometheus_port" {
  type        = number
  description = "Prometheus UI port on Front (admin only)"
  default     = 9090
}

variable "key_name" {
  type        = string
  description = "Name of the AWS key pair"
}

variable "public_key_path" {
  type        = string
  description = "Path to the SSH public key file"
}
