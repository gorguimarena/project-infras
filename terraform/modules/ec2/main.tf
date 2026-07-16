data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = [var.ami_name_filter]
  }

  owners = [var.ami_owner]
}

resource "aws_instance" "front" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.front_sg_id]
  associate_public_ip_address = true

  tags = {
    Name = "${var.project_name}-front"
    Role = "front"
  }
}

resource "aws_eip" "front" {
  count  = var.enable_front_eip ? 1 : 0
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-front-eip"
  }
}

resource "aws_eip_association" "front" {
  count         = var.enable_front_eip ? 1 : 0
  instance_id   = aws_instance.front.id
  allocation_id = aws_eip.front[0].id
}

resource "aws_instance" "back" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [var.back_sg_id]

  tags = {
    Name = "${var.project_name}-back"
    Role = "back"
  }
}

resource "aws_instance" "db" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [var.db_sg_id]

  tags = {
    Name = "${var.project_name}-db"
    Role = "db"
  }
}
