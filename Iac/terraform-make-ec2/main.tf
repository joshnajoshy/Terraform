# Create an ec2 instance 

## provider block 
provider "aws" {
  region = "eu-west-1"
}

## What service ? - name it because it makes it more readable and allows you to reference it to edit it later 
resource "aws_instance" "first_instance" {
  ## What AMI?
  ami = "ami-049442a6cf8319180" # input it in as a key value pair
  ## What type of instance?
  instance_type = "t3.micro"
  ## Please give me a public IP
  associate_public_ip_address = true
  ## Name of recource
  tags = {
    Name = "tech518-joshna-first-tf-instance"
  }
}

## syntax of hcl is {key = name}