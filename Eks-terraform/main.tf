
############################################
# EKS CLUSTER IAM ROLE
############################################

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "example" {
  name               = "eks-cluster-cloud"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_role_policy_attachment" "example-AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.example.name
}


############################################
# GET EXISTING VPC
############################################

data "aws_vpc" "runner_vpc" {
  id = "vpc-0810eec700e1fa234"
}


############################################
# GET EXISTING PUBLIC SUBNET
############################################

data "aws_subnet" "runner_public_subnet" {
  id = "subnet-07febf03d9e6449f3"
}


############################################
# GET EXISTING PUBLIC ROUTE TABLE
############################################

data "aws_route_table" "runner_public_rt" {
  route_table_id = "rtb-08a85cc814ccbb981"
}


############################################
# CREATE SECOND PUBLIC SUBNET
############################################

resource "aws_subnet" "eks_public_subnet_2" {
  vpc_id                  = data.aws_vpc.runner_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "eks-public-subnet-2"
  }
}


############################################
# ASSOCIATE SECOND SUBNET WITH ROUTE TABLE
############################################

resource "aws_route_table_association" "eks_public_subnet_2_rta" {
  subnet_id      = aws_subnet.eks_public_subnet_2.id
  route_table_id = data.aws_route_table.runner_public_rt.id
}


############################################
# EKS SUBNET IDS
############################################

locals {
  eks_subnet_ids = [
    data.aws_subnet.runner_public_subnet.id,
    aws_subnet.eks_public_subnet_2.id
  ]
}


############################################
# EKS CLUSTER
############################################

resource "aws_eks_cluster" "example" {
  name     = "eks-cloud"
  role_arn = aws_iam_role.example.arn

  vpc_config {
    subnet_ids = local.eks_subnet_ids
  }

  depends_on = [
    aws_iam_role_policy_attachment.example-AmazonEKSClusterPolicy,
  ]
}


############################################
# EKS NODE GROUP IAM ROLE
############################################

resource "aws_iam_role" "example1" {
  name = "eks-node-group-cloud"

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"

      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]

    Version = "2012-10-17"
  })
}


############################################
# NODE GROUP IAM POLICIES
############################################

resource "aws_iam_role_policy_attachment" "example-AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.example1.name
}

resource "aws_iam_role_policy_attachment" "example-AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.example1.name
}

resource "aws_iam_role_policy_attachment" "example-AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.example1.name
}


############################################
# EKS MANAGED NODE GROUP
############################################

resource "aws_eks_node_group" "example" {
  cluster_name    = aws_eks_cluster.example.name
  node_group_name = "Node-cloud"
  node_role_arn   = aws_iam_role.example1.arn

  subnet_ids = local.eks_subnet_ids

  scaling_config {
    desired_size = 1
    max_size     = 2
    min_size     = 1
  }

  instance_types = ["c7i-flex.large"]

  depends_on = [
    aws_iam_role_policy_attachment.example-AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.example-AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.example-AmazonEC2ContainerRegistryReadOnly,
  ]
}


############################################
# OUTPUTS
############################################

output "eks_cluster_name" {
  description = "EKS Cluster Name"
  value       = aws_eks_cluster.example.name
}

output "eks_cluster_endpoint" {
  description = "EKS Cluster Endpoint"
  value       = aws_eks_cluster.example.endpoint
}

output "eks_node_group_name" {
  description = "EKS Node Group Name"
  value       = aws_eks_node_group.example.node_group_name
}

output "eks_cluster_role_arn" {
  description = "EKS Cluster IAM Role ARN"
  value       = aws_iam_role.example.arn
}

output "eks_node_group_role_arn" {
  description = "EKS Node Group IAM Role ARN"
  value       = aws_iam_role.example1.arn
}