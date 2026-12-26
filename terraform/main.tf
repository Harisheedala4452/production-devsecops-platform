terraform {
  required_version = ">= 1.5"
  required_providers { aws = { source = "hashicorp/aws"
 version = "~> 5.0" } }
}
provider "aws" { region = var.region }
module "vpc" { source = "./modules/vpc"
 project = var.project }
module "iam" { source = "./modules/iam"
 project = var.project }
module "alb" {
  source = "./modules/alb"
 project = var.project
  vpc_id = module.vpc.vpc_id
 public_subnet_ids = module.vpc.public_subnet_ids
}
module "ec2" {
  source = "./modules/ec2"
 project = var.project
  instance_type = var.instance_type
 subnet_id = module.vpc.public_subnet_ids[0]
  vpc_id = module.vpc.vpc_id
 allowed_ssh_cidr = var.allowed_ssh_cidr
  iam_instance_profile = module.iam.instance_profile_name
  target_group_arn = module.alb.target_group_arn
}
output "alb_dns_name" { value = module.alb.alb_dns_name }
output "ec2_public_ip" { value = module.ec2.public_ip }
