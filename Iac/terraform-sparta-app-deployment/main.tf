provider "aws" {
  region = "eu-west-1"
}

resource "aws_security_group" "basic_app_sg" {
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # allows outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tech518-joshna-basic-app-tf-sg"
  }
}


resource "aws_instance" "first_instance" {

  ami = var.ami_id

  instance_type = var.instance_type

  associate_public_ip_address = true

  key_name = var.key_pair

  vpc_security_group_ids = [aws_security_group.basic_app_sg.id]

  # aws_security_group.basic_app_sg.id

  user_data = file("${path.module}/app-deploy.sh")

  tags = {
    Name = "tech518-joshna-first-tf-app-instance"
  }
}