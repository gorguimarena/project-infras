resource "aws_key_pair" "deployer" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)
}

# ---------------------------------------------------------------------------
# Front SG — Internet → HTTP/HTTPS ; Admin → SSH ; nothing else from Internet
# ---------------------------------------------------------------------------
resource "aws_security_group" "front" {
  name        = "${var.project_name}-front-sg"
  description = "Front: HTTP/HTTPS from Internet, SSH from admin only"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from Internet"
    from_port   = var.front_http_port
    to_port     = var.front_http_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from Internet"
    from_port   = var.front_https_port
    to_port     = var.front_https_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from admin IP only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "Grafana from admin IP only"
    from_port   = var.grafana_port
    to_port     = var.grafana_port
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "Prometheus from admin IP only"
    from_port   = var.prometheus_port
    to_port     = var.prometheus_port
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "Allow all outbound (apt, docker pull, reach Back)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-front-sg"
  }
}

# ---------------------------------------------------------------------------
# Back SG — Front → app port + SSH (bastion) ; no direct Internet ingress
# ---------------------------------------------------------------------------
resource "aws_security_group" "back" {
  name        = "${var.project_name}-back-sg"
  description = "Back: app + SSH only from Front SG"
  vpc_id      = var.vpc_id

  ingress {
    description     = "App port from Front only"
    from_port       = var.back_app_port
    to_port         = var.back_app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.front.id]
  }

  ingress {
    description     = "SSH from Front (bastion / Ansible ProxyJump)"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.front.id]
  }

  egress {
    description = "Allow all outbound (apt, docker pull, reach DB via NAT)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-back-sg"
  }
}

# ---------------------------------------------------------------------------
# DB SG — Back → DB port + SSH from Front ; no direct Internet ingress
# ---------------------------------------------------------------------------
resource "aws_security_group" "db" {
  name        = "${var.project_name}-db-sg"
  description = "DB: DB port from Back only, SSH from Front (bastion)"
  vpc_id      = var.vpc_id

  ingress {
    description     = "DB port from Back only"
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [aws_security_group.back.id]
  }

  ingress {
    description     = "SSH from Front (bastion / Ansible ProxyJump)"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.front.id]
  }

  egress {
    description = "Allow all outbound (apt, docker pull via NAT)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-db-sg"
  }
}
