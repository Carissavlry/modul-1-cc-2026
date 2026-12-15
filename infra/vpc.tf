resource "aws_vpc" "jalanhalus-vpc" {
  cidr_block           = "10.50.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_prefix}-vpc"
  }
}

resource "aws_subnet" "jalanhalus-public-subnet-1a" {
  vpc_id                  = aws_vpc.jalanhalus-vpc.id
  cidr_block              = "10.50.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_prefix}-public-subnet-1a"
  }
}

resource "aws_subnet" "jalanhalus-public-subnet-1b" {
  vpc_id                  = aws_vpc.jalanhalus-vpc.id
  cidr_block              = "10.50.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_prefix}-public-subnet-1b"
  }
}

resource "aws_subnet" "jalanhalus-private-subnet-1a" {
  vpc_id                  = aws_vpc.jalanhalus-vpc.id
  cidr_block              = "10.50.11.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_prefix}-private-subnet-1a"
  }
}

resource "aws_subnet" "jalanhalus-private-subnet-1b" {
  vpc_id                  = aws_vpc.jalanhalus-vpc.id
  cidr_block              = "10.50.12.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_prefix}-private-subnet-1b"
  }
}

# TODO: Buat dua private subnet:
# 1. resource "aws_subnet" "private_1a" (CIDR 10.50.11.0/24, AZ us-east-1a, map_public_ip_on_launch = false, tag Name = jalanhalus-private-subnet-1a)
# 2. resource "aws_subnet" "private_1b" (CIDR 10.50.12.0/24, AZ us-east-1b, map_public_ip_on_launch = false, tag Name = jalanhalus-private-subnet-1b)

resource "aws_internet_gateway" "jalanhalus-igw" {
  vpc_id = aws_vpc.jalanhalus-vpc.id

  tags = {
    Name = "${var.project_prefix}-igw"
  }
}

resource "aws_eip" "jalanhalus-nat-eip" {
  instance = aws_instance.web.id
  domain   = "vpc"

  tags = {
    Name = "${var.project_prefix}-nat-eip"
  }
}

resource "aws_nat_gateway" "jalanhalus-nat-gw" {
  allocation_id = aws_eip.jalanhalus-nat-eip.id
  subnet_id     = aws_subnet.jalanhalus-public-subnet-1a.id

  tags = {
    Name = "${var.project_prefix}-nat-gw"
  }

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.jalanhalus-igw]
}


# TODO: Buat Elastic IP (aws_eip.nat) dan NAT Gateway (aws_nat_gateway.main)
# Letakkan NAT Gateway di aws_subnet.public_1a.id dengan tag Name = jalanhalus-nat-gw.

resource "aws_route_table" "public-rt" {
  vpc_id = aws_vpc.jalanhalus-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.jalanhalus-igw.id
  }

  tags = {
    Name = "${var.project_prefix}-public-rt"
  }
}

resource "aws_route_table_association" "public-1a" {
  subnet_id      = aws_subnet.jalanhalus-public-subnet-1a.id
  route_table_id = aws_route_table.public-rt.id
}

resource "aws_route_table_association" "public-1b" {
  subnet_id      = aws_subnet.jalanhalus-public-subnet-1b.id
  route_table_id = aws_route_table.public-rt.id
}

resource "aws_route_table" "private-rt" {
  vpc_id = aws_vpc.jalanhalus-vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.jalanhalus-nat-gw.id
  }

  tags = {
    Name = "${var.project_prefix}-private-rt"
  }
}

resource "aws_route_table_association" "private-1a" {
  subnet_id      = aws_subnet.jalanhalus-private-subnet-1a.id
  route_table_id = aws_route_table.private-rt.id
}

resource "aws_route_table_association" "private-1b" {
  subnet_id      = aws_subnet.jalanhalus-private-subnet-1b.id
  route_table_id = aws_route_table.private-rt.id
}

# TODO: Buat Private Route Table dan asosiasinya mengikuti pola public route table di atas:
# 1. resource "aws_route_table" "private" pada aws_vpc.main.id dengan rute 0.0.0.0/0 ke nat_gateway_id = aws_nat_gateway.main.id dan tag Name = jalanhalus-private-rt
# 2. Dua resource "aws_route_table_association" ("private_1a" dan "private_1b") untuk menghubungkan aws_subnet.private_1a.id dan aws_subnet.private_1b.id ke aws_route_table.private.id
