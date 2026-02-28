# The core VPC (Virtual Private Cloud) resource
resource "aws_vpc" "this" {
  # The primary CIDR block for the entire network
  cidr_block           = var.vpc_cidr
  # Enable human-readable DNS names for instances
  enable_dns_hostnames = true
  # Support DNS resolution within the VPC
  enable_dns_support   = true

  # Tag the VPC for identification
  tags = {
    Name = var.vpc_name
  }
}

# The Internet Gateway (IGW) to allow traffic from the VPC to the internet
resource "aws_internet_gateway" "this" {
  # Link the IGW to the created VPC
  vpc_id = aws_vpc.this.id

  # Tag the IGW
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

# Public Subnets: Reachable directly from the internet
resource "aws_subnet" "public" {
  # Create multiple subnets based on the number of CIDR blocks provided
  count                   = length(var.public_subnet_cidrs)
  # Association with the main VPC
  vpc_id                  = aws_vpc.this.id
  # Specific IP range for this subnet
  cidr_block              = var.public_subnet_cidrs[count.index]
  # Placement in a specific Availability Zone for high availability
  availability_zone       = var.availability_zones[count.index]
  # Automatically assign public IPs to instances launched here
  map_public_ip_on_launch = true

  # Unique name tag for each public subnet
  tags = {
    Name = "${var.vpc_name}-public-subnet-${count.index + 1}"
  }
}

# Private Subnets: For secure backend resources
resource "aws_subnet" "private" {
  # Create multiple subnets based on the private CIDR list
  count             = length(var.private_subnet_cidrs)
  # Association with the main VPC
  vpc_id            = aws_vpc.this.id
  # Specific IP range for this subnet
  cidr_block        = var.private_subnet_cidrs[count.index]
  # Placement in a specific AZ
  availability_zone = var.availability_zones[count.index]

  # Unique name tag for each private subnet
  tags = {
    Name = "${var.vpc_name}-private-subnet-${count.index + 1}"
  }
}

# Elastic IP for the NAT Gateway
resource "aws_eip" "nat" {
  # Specify that this EIP is for use in a VPC
  domain = "vpc"

  # Tag the EIP
  tags = {
    Name = "${var.vpc_name}-nat-eip"
  }
}

# NAT Gateway: Allows private instances to access the internet (outbound only)
resource "aws_nat_gateway" "this" {
  # Link to the allocated Elastic IP
  allocation_id = aws_eip.nat.id
  # Place the NAT Gateway in the first PUBLIC subnet so it has internet access
  subnet_id     = aws_subnet.public[0].id

  # Tag the NAT Gateway
  tags = {
    Name = "${var.vpc_name}-nat-gw"
  }

  # Ensure the Internet Gateway is created first
  depends_on = [aws_internet_gateway.this]
}

# Route Table for Public Subnets
resource "aws_route_table" "public" {
  # Association with the main VPC
  vpc_id = aws_vpc.this.id

  # Rule: Send all all internet-bound traffic (0.0.0.0/0) to the IGW
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  # Tag the public route table
  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

# Explicitly associate the public subnets with the public route table
resource "aws_route_table_association" "public" {
  # Iterate over each public subnet
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Route Table for Private Subnets
resource "aws_route_table" "private" {
  # Association with the main VPC
  vpc_id = aws_vpc.this.id

  # Rule: Send all internet-bound traffic (0.0.0.0/0) to the NAT Gateway
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }

  # Tag the private route table
  tags = {
    Name = "${var.vpc_name}-private-rt"
  }
}

# Explicitly associate the private subnets with the private route table
resource "aws_route_table_association" "private" {
  # Iterate over each private subnet
  count          = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
