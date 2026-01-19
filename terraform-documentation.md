# Terraform

## What is "Infrastructure as Code"?
- basically the ability to build your infrastructure with code instead of doing it manually.
- usually setting up infastructure involves logging into cloud consoles then clicking buttons to create servers, networks, databases, configuring everything by hand. This is slow, inconsistent, and error-prone
- IaC solves this by letting you describe your infrastructure in files, and a tool builds it for you automatically.
- this allows you to define and get to what you want from the application without including all the steps.
- Organizations use infrastructure as code to control costs, reduce risks, and respond with speed to new business opportunities.
- IaC allows you to build, change, and manage your infrastructure in a safe, consistent, and repeatable way by defining resource configurations that you can version, reuse, and share.
- Terraform is a IaC tool that reads these files that developers create. 

## Why is Terraform so popular in the industry compared to other similar tools?
- Cloud-Agnostic Infrastructure
Terraform works across all major cloud providers, can tell github to make a repo out of the scipts you make
- Declarative Syntax
Terraform uses HashiCorp Configuration Language (HCL), which allows engineers to describe what they want rather than writing imperative logic on how to do it. This makes the code cleaner, more readable.
- State File Management
Terraform maintains a state file that tracks the infrastructure’s current state. This helps Terraform determine what changes need to be applied without re-creating everything.
- Rich Ecosystem & CI/CD Integration - with tools like Jenkins, GitHub Actions, and GitLab CI, making it ideal for automation pipelines and GitOps workflows.
- modular
- easy to use
- technically open source - 
- declaritive (not imperative)

## Examples of companies/industries that are using Terraform?
- amazon 
- walmart 
- apple 
- nvidia
- microsoft
- google 
- samsung

## Setting up Terraform 
1. Download Terraform from the HashiCorp website 1. need to download it using the hashi corp website
2. Then need to add "terraform.exe" file to PATH folder
3. Can test that terraform has installed by running "terraform --version" in GitBash and should give message Terraform v1.14.0 (or whatever version you have installed)

## Creating an EC2 instance on terraform

## first need to set up access key to allow access to aws account:
1. Need to have access keys set up for aws in order to link your account with terraform to use aws services with terraform
2. First need to go into the .aws folder or create one if you dont have one for windows go to you folders, this pc, OS(c:), users, your name, .aws
3. the .aws folder may be hidden. If it is the go to view, show, hidden items. Make sure the hidden items is ticked. 
4. inside the .aws folder create a file called config and credentials
5. inside the config file input:
`
[default]
region = eu-west-1
output = json
`
6. inside the credentials file input:
`
[default]
aws_access_key_id = ********
aws_secret_access_key = **********
`
7. make sure to save both files and now can open vs code.
8. You can check that all the credentials have loaded properly and you are connected to aws by creating a main.tf folder and inputing code:
`
```t
# this is stating what provider we are using so eg- aws
provider "aws" {
    #region
    region = "eu-west-1"

}

data "aws_caller_identity" "current" {}
# accessing our account id and outputing it back to us so we can check
output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}
 
output "aws_user_arn" {
  value = data.aws_caller_identity.current.arn
} 
```

## Once everything is set up can create an EC2 instance on aws with Terraform

1. first need to create a new folder for your terraform project eg- terraform-make-ec2 
2. inside the folder make a main.tf file
![alt text](image.png)
3. inside the main.tf file input code:
```t
## first need to state what provider you are using eg- aws 
provider "aws" {
  region = "eu-west-1"
}

## state what service you want to create and the name of it in terraform eg aws_instance and name first_instance
resource "aws_instance" "first_instance" {
  ## What AMI?
  ami = "ami-049442a6cf8319180" # input it in as a key value pair
  ## What type of instance?
  instance_type = "t3.micro"
  ## If you want the instance to have a public key need to state this as below
  associate_public_ip_address = true
  ## Name of recource - this is the name the EC2 instance will have on AWS
  tags = {
    Name = "tech518-joshna-first-tf-instance"
  }
}
```

4. create a gitbash terminal and navigate to the folder that your main.tf folder is in for the current terraform project you're working on.
5. Now can run `terraform init` to initislise project this will create terraform lock folders and tf state folders which are sensitive so make sure to not include them if tracking files with github. Make sure to put them inside a .gitignore file
6. Can run command `terraform fmt` to format main file 
7. then run command `terraform plan` this will layout the plan of what terraform is going to do.
![alt text](image-1.png)
8. finally run command `terraform apply` to apply code and create EC2 instance. When promted type yes. 
9. can check that this has been created by going onto aws and check on instances to see if your instance running. 
![alt text](image-2.png)
![alt text](image-3.png)
10. once done with instance run command `terraform destroy` and when prometed type yes. This will delete everything that terraform has created.
![alt text](image-4.png)

## Deploying Sparta app on terraform with a new security group, variables and user data to automate the process fully

1. Create a new folder for new terraform project eg- terraform-sparta-app-deployment
2. Create a main.tf file
3. Input code: 
```t
## state the provider that youre using
provider "aws" {
  region = "eu-west-1"
}

## this is creating a new security group with terraform name "basic_app_sg" 
resource "aws_security_group" "basic_app_sg" {
  ## the ingress is where you can state the rules for the security group. You can state the different ports that have access to your instance so this one has an SSH one
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ## this allows inbound traffic on port 80 so the application can be accessed from the internet.
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # this allows all outbound traffic to any destination.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # name of the security group on aws
  tags = {
    Name = "tech518-joshna-basic-app-tf-sg"
  }
}
```
![alt text](image-5.png)
1. to create variables in terraform create a variables.tf file.
2. input this into the file to create a variable:

```t
variable "instance_type" {
  type        = string
  description = "EC2 instance type for node20 app deployment"
  default     = "t3.micro"
}
```

6. then within your main.tf file use `var.instance_type` to access the variable data in your main file.
7. if using tfvars variables to change the data then need to use commands `terraform plan -var-file="db_instance.tfvars"` and `terraform apply -var-file="db_instance.tfvars"` to run it with the data in that file.
## this is creating a new instance with the security group created
```t
resource "aws_instance" "first_instance" {
  ## state your app ami. 
  ami = var.ami_id
  ## stating your instance type eg t3.micro
  instance_type = var.instance_type
  ## stating we want a public key
  associate_public_ip_address = true
  ## adding a key pair so that we can ssh into ec2 if needed
  key_name = var.key_pair
  ## associating this instance with the security group we created
  vpc_security_group_ids = [aws_security_group.basic_app_sg.id]

  ## this adding user data to your instance to start the app automatically. Using the user data you have used in your shell script. 
  user_data = file("${path.module}/app-deploy.sh")
  ## name of ec2 instance on aws
  tags = {
   Name = "tech518-joshna-first-tf-app-instance"
  }
}
```
![alt text](image-6.png)
7. to add user data need to create a shell script file eg app-deploy.sh in the terraform folder and add your user data script into this folder to run your app. My script is:
```bash
  #!/bin/bash

  # Wait for everything to be ready - User Data runs very fast!
  sleep 15

  # user data runs as root!
  cd /home/ubuntu

  # cd to correct folder
  cd se-sparta-test-app
  cd app

  # npm install
  sudo npm install

  # start app
  pm2 start app.js
```
1. Now can run commands `terraform init`, `terraform plan`, `terraform apply`. 
2. Check that your instance is running on aws and can see your website with public ip address.
![alt text](<Screenshot 2025-11-23 221256.png>)

## Automating creating a github repository with terraform.

1. Need to create or find github token for your account
2. Create a new folder for terraform project eg terraform-github-repo
3. create a main.tf file and variables.tf file
4. in the variables.tf file add your github token make sure to not push this data into github
```t
variable "github_token" {
  type = string
  description = "github token"
  default = "******"
}
```
5. In your main.tf file use code:
![alt text](image-7.png)
6. so you state what provider you are using eg github and what recource you are making. 
7. then run commands `terraform init`, `terraform plan`, `terraform apply` to create 
8. check your github account to check that a repository has been made.
![alt text](image-8.png)

## Automating deploying the sparta app and db with terraform and user data

1. Create a new folder for new terraform project eg- terraform-sparta-app-deployment
2. Create a main.tf file
3. Input code:
```t
# 1. state the provider
provider "aws" {
    region = "eu-west-1"
}
# 2. need to create a security group for the app 
# below is stating what resource you want to create eg aws_security_group then name of resource on terraform eg basic_app_sg
resource "aws_security_group" "basic_app_sg" {
# 3. add security rules
# below is adding inbound rules so allowing ssh traffic
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
# adding inbound rule to allow traffic from the internet so people can see the app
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
# 4. Need to create a security group for the database
resource "aws_security_group" "basic_db_sg" {
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
# below is allowing connection to mongodb
  ingress {
    description = "Custom TCP"
    from_port   = 27017
    to_port     = 27017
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
    Name = "tech518-joshna-basic-app-tf-sg"
  }
}
# 5. Create a db instance resource
resource "aws_instance" "db_instance" {
    ami = var.db_ami_id

    instance_type = var.instance_type

    vpc_security_group_ids = [aws_security_group.basic_db_sg.id]

    associate_public_ip_address = true

    key_name = var.key_pair

    tags = {
        Name = "tech518-joshna-first-tf-app-instance"
    }

}
# 6. Create an app instance resource
resource "aws_instance" "app_instance" {

  ami = var.app_ami_id

  instance_type = var.instance_type

  associate_public_ip_address = true

  key_name = var.key_pair

  vpc_security_group_ids = [aws_security_group.basic_app_sg.id]

  # aws_security_group.basic_app_sg.id
# 7. Add user data to connect app to db being created with aws_instance.db_instance.public_ip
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
```

## Automating deploying the sparta app and db with custom VPC and subnets.
1. Create a new folder for new terraform project eg- terraform-vpc-and-subnets-with-app-and-db
2. Create a main.tf file
3. Input code:
```t
# 4. state provider
provider "aws" {
  region = "eu-west-1"

}
# 5. state the resource you want to create eg VPC
resource "aws_vpc" "basic-vpc" {
# 6. Need to state the coidr_block for this vpc
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"
# 7. Name the vpc on aws
  tags = {
    Name = "tech518-joshna-basic-vpc-tf"
  }
}
# 8. Create a public and private subnet buy stating that you want to create a subnet
resource "aws_subnet" "public_subnet" {
# 9. Select your vpc to associate your subnet with
  vpc_id                  = aws_vpc.basic-vpc.id
# 10. State the cidr_block for your public subnet so what ip addresses you want to associate with your public subnet
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
# 11. Name of public subnet on aws
  tags = {
    Name = "tech518-joshna-public-subnet-tf"
  }
}
# 12. Create a private subnet
resource "aws_subnet" "private_subnet" {
# 13. Select your vpc to associate your subnet with
  vpc_id     = aws_vpc.basic-vpc.id
# 14. State the cidr_block for your private subnet so what ip addresses you want to associate with your private subnet
  cidr_block = "10.0.3.0/24"
# 15. Name of public subnet on aws
  tags = {
    Name = "tech518-joshna-private-subnet-tf"
  }
}
# 16. Create a internet gateway by creating an internet gateway (igw) resource so your public subnet can access the internet
resource "aws_internet_gateway" "igw" {
# 17. Select your vpc to associate your igw with
  vpc_id = aws_vpc.basic-vpc.id
# 18. Name of igw on aws
  tags = {
    Name = "tech518-joshna-basic-vpc-ig-tf"
  }
}
# 19. Create a route table by creating a route table resource 
resource "aws_route_table" "route_table" {
# 20. Select your vpc to associate your igw with
  vpc_id = aws_vpc.basic-vpc.id
# 21. Add route to the interent via the igw
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
# 22. Name of route table on aws
  tags = {
    Name = "tech518-joshna-basic-vpc-rt-tf"
  }
}
# 23. Associate route table with your public subnet
resource "aws_route_table_association" "route_table_association" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.route_table.id
}
# 24. Create a security group for your public subnet for the app instance 
resource "aws_security_group" "public_sg" {
# 25. Associate it with your vpc
  vpc_id = aws_vpc.basic-vpc.id

# 26. Add security rules to allow incoming traffic to access your app 
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
# 27. This allows internet traffic to access your app 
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
# 28. Name of security group on aws
  tags = {
    Name = "tech518-joshna-nodejs-public-subnet-sg-tf"
  }
}
# 29. Create a security group for your private subnet for you db instance
resource "aws_security_group" "private_sg" {
  vpc_id = aws_vpc.basic-vpc.id

# 30. Add security rules to allow your app instance to access your db instance
  ingress {
    description = "public subnet"
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
# 31. This is specifying your ip address accosiated with your public subnet for your app instance.
    cidr_blocks = ["10.0.2.0/24"]
  } 
  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["10.0.2.0/24"]
  }
 # opening all ports out
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

#32. Name of security group on aws
  tags = {
    Name = "tech518-joshna-db-private-subnet-sg-tf"
  }
}
# 33. Create a db instance for your database by stating the resource you want to create.
resource "aws_instance" "db_instance" {
# 34. State the AMI id of your db instance
  ami = "ami-00fd7508abbee22ed"

  # What instance type
  instance_type = "t3.micro"
# 35. Add private subnet id to associate your db instance with your private subnet.
  subnet_id              = aws_subnet.private_subnet.id
# 36. Add your db security group id to associate it with this instance
  vpc_security_group_ids = [aws_security_group.private_sg.id]
# 37. Add your ssh key pair name 
  key_name = "tech518-joshna-key-pair"

# 38. Name instance on AWS
  tags = {
    Name = "tech518-joshna-db-instance-tf"
  }

}
# 39. Create an app instance for your app by stating the resource you want to create.
resource "aws_instance" "basic_instance" {
# 40. Add your app AMI id to create an app instance
  ami = "ami-0a1086377263dee6e"

# 41. state what instance type you want to use 
  instance_type = "t3.micro"
# 42. state the public subnet you want to associate with your app instance
  subnet_id              = aws_subnet.public_subnet.id
# 43. State your public security group id that you made
  vpc_security_group_ids = [aws_security_group.public_sg.id]
# 44. Assigned public IP to your app instance to see your app on the web.
  associate_public_ip_address = true
# 45. Add ssh key pair to log into your app instance if needed
  key_name = "tech518-joshna-key-pair"
# 46. Add user data script to automatically deploy your app on the instance with database connection.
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
  # Name instance on AWS
  tags = {
    Name = "tech518-joshna-nodejs-app-instance-tf"
  }

}
```
# 47. log on to your aws account and check if a db and app instance has been created.
![alt text](<Screenshot 2026-01-16 154004.png>)
# 48. Check both instance are associated with your vpc that you created 
![alt text](<Screenshot 2026-01-16 154040.png>)
![alt text](<Screenshot 2026-01-16 154059.png>)
# 49. Check your vpc has been created by navigating to the VPC section on aws
![alt text](<Screenshot 2026-01-16 154129.png>)
# 50. Ensure that the resource map on your VPC looks like the image below.
![alt text](<Screenshot 2026-01-16 154158.png>)
# 51. Finally check that you can see your app and database running on the public ip address
![alt text](<Screenshot 2026-01-16 154158-1.png>)
![alt text](<Screenshot 2026-01-16 154259.png>)

- can add depends_on in main.tf when creating 2 instances if one depends in the oither can make the apply wait until eg db instance is creates before creating the app instance 














