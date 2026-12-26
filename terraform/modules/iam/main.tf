variable "project" { type = string }
resource "aws_iam_role" "ec2" {
  name = "${var.project}-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow",
                   Principal = { Service = "ec2.amazonaws.com" } }]
  })
}
# Least privilege: read-only ECR pull + CloudWatch logs. No admin.
resource "aws_iam_role_policy_attachment" "ecr_read" {
  role = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}
resource "aws_iam_role_policy_attachment" "cw_agent" {
  role = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}
resource "aws_iam_instance_profile" "this" {
  name = "${var.project}-profile"
 role = aws_iam_role.ec2.name
}
output "instance_profile_name" { value = aws_iam_instance_profile.this.name }
