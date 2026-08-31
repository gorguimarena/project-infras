module "network" {
  source = "./modules/network"

  project_name        = var.project_name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
}

module "security" {
  source = "./modules/security"

  project_name     = var.project_name
  vpc_id           = module.network.vpc_id
  admin_cidr       = var.admin_cidr
  front_http_port  = var.front_http_port
  front_https_port = var.front_https_port
  back_app_port    = var.back_app_port
  db_port          = var.db_port
  grafana_port     = var.grafana_port
  prometheus_port  = var.prometheus_port
  key_name         = var.key_name
  public_key_path  = var.public_key_path
}

module "ec2" {
  source = "./modules/ec2"

  project_name      = var.project_name
  instance_type     = var.instance_type
  ami_name_filter   = var.ami_name_filter
  ami_owner         = var.ami_owner
  key_name          = module.security.key_name
  public_subnet_id  = module.network.public_subnet_id
  private_subnet_id = module.network.private_subnet_id
  front_sg_id       = module.security.front_sg_id
  back_sg_id        = module.security.back_sg_id
  db_sg_id          = module.security.db_sg_id
  enable_front_eip  = var.enable_front_eip
}
