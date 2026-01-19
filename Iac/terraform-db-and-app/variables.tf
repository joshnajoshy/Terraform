variable "instance_type" {
  type = string
  description = "Ec2 instance type"
  default = "t3.micro"
}

variable "key_pair" {
  type = string
  description = "Ec2 instance type"
  default = "tech518-joshna-key-pair"
}

variable "app_ami_id" {
  type = string
  description = "ami id"
  default = "ami-0a1086377263dee6e"
}

variable "db_ami_id" {
  type = string
  description = "db ami id"
  default = "ami-00fd7508abbee22ed"
}