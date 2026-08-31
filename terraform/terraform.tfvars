# =============================================================================
# MediShop — Terraform variables
# Remplace admin_cidr par TON IP publique (curl -s https://checkip.amazonaws.com)
# =============================================================================

region            = "eu-north-1"
project_name      = "medishop"
availability_zone = "eu-north-1a"

vpc_cidr            = "10.0.0.0/16"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.2.0/24"

# SSH Front autorisé uniquement depuis cette IP (détectée automatiquement)
admin_cidr = "41.214.49.33/32"

instance_type   = "t3.micro"
ami_name_filter = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
ami_owner       = "099720109477"

key_name        = "medishop-key"
public_key_path = "../id_rsa_ansible.pub"

front_http_port  = 80
front_https_port = 443
back_app_port    = 3000
db_port          = 5432
grafana_port     = 3001
prometheus_port  = 9090

# Elastic IP sur Front (optionnel, facturé si instance arrêtée)
enable_front_eip = false
