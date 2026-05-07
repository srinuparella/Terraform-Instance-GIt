# -------------------
# VPC
# -------------------
resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main-vpc"
  }
}

# -------------------
# Public Subnet
# -------------------
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}

# -------------------
# Internet Gateway
# -------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main_vpc.id

  tags = {
    Name = "main-igw"
  }
}

# -------------------
# Route Table
# -------------------
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-rt"
  }
}

# -------------------
# Route Table Association
# -------------------
resource "aws_route_table_association" "rta" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# -------------------
# Security Group
# Allow ALL inbound/outbound
# -------------------
resource "aws_security_group" "allow_all" {
  name        = "allow-all"
  description = "Allow all inbound outbound traffic"
  vpc_id      = aws_vpc.main_vpc.id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "allow-all-sg"
  }
}

# -------------------
# EC2 Instances
# -------------------
resource "aws_instance" "servers" {
  count         = 3
  ami           = "ami-0eb38b817b93460ac" # Amazon Linux 2023 (Mumbai)
  instance_type = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.allow_all.id]
  associate_public_ip_address = true
  key_name = "pem200426"

  tags = {
    # Name = "server-${count.index + 1}"
    Name = ["nginx", "server-1", "server-2"][count.index]
  }
}

# -------------------
# Outputs
# -------------------
output "server_public_ips" {
  value = aws_instance.servers[*].public_ip
}