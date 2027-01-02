# Custom 2-AZ VPC, NAT Gateway, PrivateLink and NACL

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  # Enable DNS support and hostnames for the VPC (for interface endpoints, such as Bedrock using PrivateLink)
  # Avoids unnecessary hops back out to the internet for an AI response
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "fun-with-aws-vpc"
  }
}

# Public Subnets (creating one for AZ-1 and AZ-2, for when we eventually add an ALB)
resource "aws_subnet" "public_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "fun-with-aws-public-a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "fun-with-aws-public-b"
  }
}

# Private Subnets (creating one for AZ-1 and AZ-2, where EC2 instances will sit and the ALB will route traffic to)
resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.10.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "fun-with-aws-private-a"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.20.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "fun-with-aws-private-b"
  }
}

# Internet Gateway + Public Route Table
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "fun-with-aws-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

# "any traffic destined to a public IP address should go through the internet gateway"
# Internet Gateway then routes that traffic to the internet
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "fun-with-aws-public-rt"
  }
}

# Associate route table with public subnets
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# NAT Gateway placed in public subnet A + private route table
# Our EC2 instance will be kept private - and it will use the NAT Gateway to access the internet for updates and other outbound traffic.
# This keeps the EC2 instance completely private while still allowing it to access the internet for necessary outbound traffic.

# Elastic IP for NAT Gateway (will serve as source/destination public IP for internet traffic from private subnets)
resource "aws_eip" "nat" {
  domain = "vpc"
  tags = {
    Name = "fun-with-aws-nat-eip"
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id    = aws_subnet.public_a.id
  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "fun-with-aws-nat-gw"
  }
}

# Outbound traffic from private subnets will go through the NAT Gateway
# NAT Gateway forwards traffic with its own public IP address to the IGW, and then out to the internet
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "fun-with-aws-private-rt"
  }
}

# Associate route table with private subnets
resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}

# Custom Stateless NACL on the private subnets
resource "aws_network_acl" "private" {
  vpc_id = aws_vpc.main.id
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]

# Ingress and egress rules for the private subnets NACL
# Ingress - Allow all traffic within the VPC and TCP traffic from ephemeral ports from anywhere
# Egress - Allow all traffic within the VPC and TCP traffic to HTTPS from anywhere
  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = aws_vpc.main.cidr_block
    from_port = 0
    to_port   = 0
  }

  ingress {
    protocol = "tcp"
    rule_no = 200
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port = 1024
    to_port   = 65535
  }

  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = aws_vpc.main.cidr_block
    from_port = 0
    to_port   = 0
  }

  egress {
    protocol = "tcp"
    rule_no = 200
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port = 443
    to_port   = 443
  }

  tags = {
    Name = "fun-with-aws-private-nacl"
  }
}

# Bedrock Interface VPC Endpoint security group (via PrivateLink)
resource "aws_security_group" "vpce_sg" {
    name        = "fun-with-aws-vpce-sg"
    description = "Allow HTTPS from FastAPI EC2 Security Group to Bedrock PrivateLink"
    vpc_id      = aws_vpc.main.id

    # ingress {
    #     description = "Allow HTTPS from FastAPI EC2 Security Group"
    #     from_port   = 443
    #     to_port     = 443
    #     protocol    = "tcp"
    #     security_groups = [aws_security_group.fastapi_sg.id]
    # }
    ingress = [] # intentionally adding this to watch Bedrock timeout!

    tags = {
        Name = "fun-with-aws-vpce-sg"
    }
}

# Drops a private interface VPC endpoint for Bedrock via PrivateLink inside of each private subnet
# When EC2 calls Bedrock via PrivateLink, traffic will go through this VPC endpoint
resource "aws_vpc_endpoint" "bedrock" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.us-east-1.bedrock-runtime"
  vpc_endpoint_type = "Interface"
  subnet_ids        = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  security_group_ids = [aws_security_group.vpce_sg.id]
  private_dns_enabled = true
  
  tags = {
    Name = "fun-with-aws-bedrock-vpce"
  }
}