variable "region" { type = string
 default = "us-east-1" }
variable "project" { type = string
 default = "production-devsecops-platform" }
variable "instance_type" { type = string
 default = "t3.micro" }
variable "allowed_ssh_cidr" { type = string
 default = "127.0.0.1/32" } # set to your IP /32
# never 0.0.0.0/0
