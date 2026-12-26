variable "project" { type = string }
data "aws_availability_zones" "available" { state = "available" }
resource "aws_vpc" "this" {
  cidr_block = "10.0.0.0/16"
 enable_dns_hostnames = true
  tags = { Name = "${var.project}-vpc" }
}
resource "aws_internet_gateway" "this" { vpc_id = aws_vpc.this.id }
resource "aws_subnet" "public" {
  count = 2
 vpc_id = aws_vpc.this.id
  cidr_block = "10.0.${count.index + 1}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true
  tags = { Name = "${var.project}-public-${count.index + 1}" }
}
resource "aws_subnet" "private" {
  count = 2
 vpc_id = aws_vpc.this.id
  cidr_block = "10.0.${count.index + 11}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = { Name = "${var.project}-private-${count.index + 1}" }
}
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route { cidr_block = "0.0.0.0/0"
 gateway_id = aws_internet_gateway.this.id }
}
resource "aws_route_table_association" "public" {
  count = 2
 subnet_id = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}
# NOTE: NAT Gateway for private subnets omitted on purpose (cost). Add only if needed.
output "vpc_id" { value = aws_vpc.this.id }
output "public_subnet_ids" { value = aws_subnet.public[*].id }
output "private_subnet_ids" { value = aws_subnet.private[*].id }
