provider "aws" {
    region = "eu-west-1"
    
    # Terraform will download all the required dependencies / plugins when you run "terraform init"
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

resource "aws_security_group" "basic_db_sg" {
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Custom TCP"
    from_port   = 27017
    to_port     = 27017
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

resource "aws_instance" "db_instance" {
    ami = var.db_ami_id

    instance_type = var.instance_type

    # We want auto-assigned public IP if you dont do that then it wont produce one
    vpc_security_group_ids = [aws_security_group.basic_db_sg.id]

    associate_public_ip_address = true

    key_name = var.key_pair

    tags = {
        Name = "tech518-joshna-first-tf-app-instance"
    }

}

resource "aws_instance" "app_instance" {

  ami = var.app_ami_id

  instance_type = var.instance_type

  associate_public_ip_address = true

  key_name = var.key_pair

  vpc_security_group_ids = [aws_security_group.basic_app_sg.id]

  # aws_security_group.basic_app_sg.id

  user_data = <<-EOF
            #!/bin/bash

            # Wait for everything to be ready - User Data runs very fast!
            sleep 15

            # user data runs as root!
            cd /home/ubuntu

            # cd to correct folder
            cd se-sparta-test-app
            cd app

            # DB connection env var
            export DB_HOST=mongodb://${aws_instance.db_instance.public_ip}:27017/posts

            # npm install
            sudo npm install

            # seed database
            node seeds/seed.js

            # start app
            pm2 start app.js

            EOF

  tags = {
    Name = "tech518-joshna-first-tf-app-instance"
  }
}