
# Get latest Ubuntu 24.04 AMI

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# VPC

resource "aws_vpc" "runner_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# Internet Gateway

resource "aws_internet_gateway" "runner_igw" {
  vpc_id = aws_vpc.runner_vpc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Public Subnet

resource "aws_subnet" "runner_public_subnet" {
  vpc_id                  = aws_vpc.runner_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

# Public Route Table

resource "aws_route_table" "runner_public_rt" {
  vpc_id = aws_vpc.runner_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.runner_igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

# Route Table Association

resource "aws_route_table_association" "runner_public_rta" {
  subnet_id      = aws_subnet.runner_public_subnet.id
  route_table_id = aws_route_table.runner_public_rt.id
}

# Security Group

resource "aws_security_group" "runner_sg" {
  name        = "${var.project_name}-sg"
  description = "Security group for GitHub Actions Runner"
  vpc_id      = aws_vpc.runner_vpc.id

  # SSH
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # HTTP
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # sonarqube
  ingress {
    description = "SonarQube"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}

# EC2 Instance

resource "aws_instance" "github_runner" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.runner_public_subnet.id
  vpc_security_group_ids = [aws_security_group.runner_sg.id]
  key_name               = var.key_name

  # Attach IAM Instance Profile
  iam_instance_profile = aws_iam_instance_profile.runner_profile.name

  # Existing User Data Script
  user_data = file(var.user_data_path)

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "${var.project_name}-ec2"
  }

  depends_on = [
    aws_iam_role_policy_attachment.runner_policy_attachment
  ]
}

# Elastic IP

resource "aws_eip" "runner_eip" {
  domain   = "vpc"
  instance = aws_instance.github_runner.id

  tags = {
    Name = "${var.project_name}-eip"
  }
}