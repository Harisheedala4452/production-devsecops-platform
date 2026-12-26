variable "project" { type = string }
variable "instance_type" { type = string }
variable "subnet_id" { type = string }
variable "vpc_id" { type = string }
variable "allowed_ssh_cidr" { type = string }
variable "iam_instance_profile" { type = string }
variable "target_group_arn" { type = string }
data "aws_ami" "ubuntu" {
  most_recent = true
 owners = ["099720109477"] # Canonical
  filter { name = "name"
 values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"] }
}
resource "aws_security_group" "ec2" {
  name = "${var.project}-ec2-sg"
 vpc_id = var.vpc_id
  ingress { from_port = 22
 to_port = 22
 protocol = "tcp"
 cidr_blocks = [var.allowed_ssh_cidr] }
  ingress { from_port = 8080
 to_port = 8080
 protocol = "tcp"
 cidr_blocks = ["10.0.0.0/16"] }
  egress { from_port = 0
 to_port = 0
 protocol = "-1"
 cidr_blocks = ["0.0.0.0/0"] }
}
resource "aws_instance" "this" {
  ami = data.aws_ami.ubuntu.id
 instance_type = var.instance_type
  subnet_id = var.subnet_id
 vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile = var.iam_instance_profile
  metadata_options { http_tokens = "required" } # IMDSv2 only
  root_block_device { encrypted = true
 volume_size = 20 }
  tags = { Name = "${var.project}-ec2" }
}
resource "aws_lb_target_group_attachment" "app" {
  target_group_arn = var.target_group_arn
 target_id = aws_instance.this.id
 port = 8080
}
output "public_ip" { value = aws_instance.this.public_ip }
output "instance_id" { value = aws_instance.this.id }
