provider "aws" {
  region = "eu-west-1"

}

resource "aws_vpc" "basic-vpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "tech518-joshna-basic-vpc-tf"
  }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.basic-vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "eu-west-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "tech518-joshna-public-subnet-tf"
  }
}

resource "aws_subnet" "private_subnet" {
  vpc_id     = aws_vpc.basic-vpc.id
  cidr_block = "10.0.3.0/24"
  availability_zone       = "eu-west-1b"
  tags = {
    Name = "tech518-joshna-private-subnet-tf"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.basic-vpc.id

  tags = {
    Name = "tech518-joshna-basic-vpc-ig-tf"
  }
}

resource "aws_route_table" "route_table" {
  vpc_id = aws_vpc.basic-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "tech518-joshna-basic-vpc-rt-tf"
  }
}

resource "aws_route_table_association" "route_table_association" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.route_table.id
}

resource "aws_security_group" "public_sg" {
  vpc_id = aws_vpc.basic-vpc.id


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
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tech518-joshna-nodejs-public-subnet-sg-tf"
  }
}

resource "aws_security_group" "private_sg" {
  vpc_id = aws_vpc.basic-vpc.id


  ingress {
    description = "public subnet"
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    cidr_blocks = ["10.0.2.0/24"]
  }


  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["10.0.2.0/24"]
  }


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }


  tags = {
    Name = "tech518-joshna-db-private-subnet-sg-tf"
  }
}

resource "aws_instance" "db_instance" {

  ami = "ami-00fd7508abbee22ed"

  instance_type = "t3.micro"

  subnet_id              = aws_subnet.private_subnet.id
  vpc_security_group_ids = [aws_security_group.private_sg.id]

  key_name = "tech518-joshna-key-pair"

  tags = {
    Name = "tech518-joshna-db-instance-tf"
  }

}

resource "aws_instance" "basic_instance" {
  ami = "ami-0a1086377263dee6e"

  instance_type = "t3.micro"

  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.public_sg.id]

  # We want auto-assigned public IP if you dont do that then it wont produce one
  associate_public_ip_address = true

  key_name = "tech518-joshna-key-pair"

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
            export DB_HOST=mongodb://${aws_instance.db_instance.private_ip}:27017/posts

            # npm install
            sudo npm install

            # seed database
            node seeds/seed.js

            # start app
            pm2 start app.js

            EOF
  tags = {
    Name = "tech518-joshna-nodejs-app-instance-tf"
  }

}