
# ==========================================
# IAM ROLE
# ==========================================

resource "aws_iam_role" "runner_role" {
  name = "${var.project_name}-role"

  # Trust relationship: EC2 can assume this role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-role"
  }
}


# ==========================================
# CUSTOM IAM POLICY
# ==========================================

resource "aws_iam_policy" "runner_policy" {
  name        = "${var.project_name}-policy"
  description = "Permissions for GitHub Actions Runner"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },
      {
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ]

        Resource = "*"
      },
      {
        Effect = "Allow"

        Action = [
          "eks:DescribeCluster"
        ]

        Resource = "*"
      },
      {
        Effect = "Allow"

        Action = [
          "sts:GetCallerIdentity"
        ]

        Resource = "*"
      }
    ]
  })
}


# ==========================================
# ATTACH CUSTOM POLICY TO ROLE
# ==========================================

resource "aws_iam_role_policy_attachment" "runner_policy_attachment" {
  role       = aws_iam_role.runner_role.name
  policy_arn = aws_iam_policy.runner_policy.arn
}


# ==========================================
# AWS MANAGED ADMINISTRATOR POLICY
# ==========================================

resource "aws_iam_role_policy_attachment" "runner_admin_attachment" {
  role       = aws_iam_role.runner_role.name

  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}


# ==========================================
# IAM INSTANCE PROFILE
# ==========================================

resource "aws_iam_instance_profile" "runner_profile" {
  name = "${var.project_name}-instance-profile"

  role = aws_iam_role.runner_role.name
}