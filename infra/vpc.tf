resource "aws_vpc" "main" {
  cidr_block           = "10.50.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_prefix}-vpc"
  }
}

resource "aws_subnet" "public_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.50.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_prefix}-public-subnet-1a"
  }
}

resource "aws_subnet" "public_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.50.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_prefix}-public-subnet-1b"
  }
}

# TODO: Buat dua private subnet:
# 1. resource "aws_subnet" "private_1a" (CIDR 10.50.11.0/24, AZ us-east-1a, map_public_ip_on_launch = false, tag Name = jalanhalus-private-subnet-1a)
# 2. resource "aws_subnet" "private_1b" (CIDR 10.50.12.0/24, AZ us-east-1b, map_public_ip_on_launch = false, tag Name = jalanhalus-private-subnet-1b)

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_prefix}-igw"
  }
}

# TODO: Buat Elastic IP (aws_eip.nat) dan NAT Gateway (aws_nat_gateway.main)
# Letakkan NAT Gateway di aws_subnet.public_1a.id dengan tag Name = jalanhalus-nat-gw.

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_prefix}-public-rt"
  }
}

resource "aws_route_table_association" "public_1a" {
  subnet_id      = aws_subnet.public_1a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_1b" {
  subnet_id      = aws_subnet.public_1b.id
  route_table_id = aws_route_table.public.id
}

# TODO: Buat Private Route Table dan asosiasinya mengikuti pola public route table di atas:
# 1. resource "aws_route_table" "private" pada aws_vpc.main.id dengan rute 0.0.0.0/0 ke nat_gateway_id = aws_nat_gateway.main.id dan tag Name = jalanhalus-private-rt
# 2. Dua resource "aws_route_table_association" ("private_1a" dan "private_1b") untuk menghubungkan aws_subnet.private_1a.id dan aws_subnet.private_1b.id ke aws_route_table.private.id
