variable "project" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
resource "aws_security_group" "alb" {
  name = "${var.project}-alb-sg"
 vpc_id = var.vpc_id
  ingress { from_port = 80
 to_port = 80
 protocol = "tcp"
 cidr_blocks = ["0.0.0.0/0"] }
  egress { from_port = 0
 to_port = 0
 protocol = "-1"
 cidr_blocks = ["0.0.0.0/0"] }
}
resource "aws_lb" "this" {
  name = substr("${var.project}-alb", 0, 32)
 load_balancer_type = "application"
  subnets = var.public_subnet_ids
 security_groups = [aws_security_group.alb.id]
}
resource "aws_lb_target_group" "app" {
  name = substr("${var.project}-tg", 0, 32)
 port = 8080
 protocol = "HTTP"
 vpc_id = var.vpc_id
  health_check { path = "/health"
 matcher = "200" }
}
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
 port = 80
 protocol = "HTTP"
  default_action { type = "forward"
 target_group_arn = aws_lb_target_group.app.arn }
}
output "alb_dns_name" { value = aws_lb.this.dns_name }
output "target_group_arn" { value = aws_lb_target_group.app.arn }
