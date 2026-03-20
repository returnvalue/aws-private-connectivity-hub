# AWS provider configuration for LocalStack
provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    apigateway     = "http://localhost:4566"
    cloudformation = "http://localhost:4566"
    cloudwatch     = "http://localhost:4566"
    dynamodb       = "http://localhost:4566"
    ec2            = "http://localhost:4566"
    es             = "http://localhost:4566"
    firehose       = "http://localhost:4566"
    iam            = "http://localhost:4566"
    kinesis        = "http://localhost:4566"
    lambda         = "http://localhost:4566"
    route53        = "http://localhost:4566"
    redshift       = "http://localhost:4566"
    s3             = "http://s3.localhost.localstack.cloud:4566"
    secretsmanager = "http://localhost:4566"
    ses            = "http://localhost:4566"
    sns            = "http://localhost:4566"
    sqs            = "http://localhost:4566"
    ssm            = "http://localhost:4566"
    stepfunctions  = "http://localhost:4566"
    sts            = "http://localhost:4566"
    elb            = "http://localhost:4566"
    elbv2          = "http://localhost:4566"
    rds            = "http://localhost:4566"
    autoscaling    = "http://localhost:4566"
  }
}

# VPC: The secure network for our private connectivity lab
resource "aws_vpc" "private_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "private-connectivity-vpc"
  }
}

# Internet Gateway: Required for the NAT Gateway in the public subnet
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.private_vpc.id
  tags = { Name = "connectivity-igw" }
}

# Public Subnet: Hosts the NAT Gateway
resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.private_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  tags = { Name = "public-subnet" }
}

# Private Subnet: Completely isolated from direct internet access
resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.private_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1a"
  tags = { Name = "private-subnet" }
}

# Elastic IP: Static IP for the NAT Gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"
  tags   = { Name = "nat-eip" }
}

# NAT Gateway: Allows private subnet instances to reach the internet
resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id
  tags          = { Name = "connectivity-nat-gw" }

  depends_on = [aws_internet_gateway.igw]
}

# Route Table for Private Subnet: Routes traffic through the NAT Gateway
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.private_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.id
  }

  tags = { Name = "private-rt" }
}

# Associate Private Subnet with Private Route Table
resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}

# S3 Gateway Endpoint: Secure access to S3 without internet/NAT
resource "aws_vpc_endpoint" "s3_gateway" {
  vpc_id            = aws_vpc.private_vpc.id
  service_name      = "com.amazonaws.us-east-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private_rt.id]

  tags = { Name = "s3-gateway-endpoint" }
}

# EC2 Interface Endpoint (PrivateLink): Secure access to EC2 API
resource "aws_vpc_endpoint" "ec2_interface" {
  vpc_id              = aws_vpc.private_vpc.id
  service_name        = "com.amazonaws.us-east-1.ec2"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private_subnet.id]
  private_dns_enabled = true

  security_group_ids = [aws_security_group.endpoint_sg.id]

  tags = { Name = "ec2-interface-endpoint" }
}

# Security Group for Interface Endpoints: Allows HTTPS from within the VPC
resource "aws_security_group" "endpoint_sg" {
  name        = "endpoint-sg"
  description = "Allow inbound HTTPS for VPC endpoints"
  vpc_id      = aws_vpc.private_vpc.id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.private_vpc.cidr_block]
  }
}

# Outputs: Key identifiers for our Private Connectivity Hub
output "nat_gateway_public_ip" {
  value = aws_eip.nat_eip.public_ip
}

output "s3_gateway_id" {
  value = aws_vpc_endpoint.s3_gateway.id
}

output "ec2_interface_id" {
  value = aws_vpc_endpoint.ec2_interface.id
}
