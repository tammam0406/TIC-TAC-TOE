
output "vpc_id" {
  value = aws_vpc.runner_vpc.id
}

output "public_subnet_id" {
  value = aws_subnet.runner_public_subnet.id
}

output "security_group_id" {
  value = aws_security_group.runner_sg.id
}

output "ec2_instance_id" {
  value = aws_instance.github_runner.id
}

output "ec2_public_ip" {
  value = aws_instance.github_runner.public_ip
}

output "ec2_private_ip" {
  value = aws_instance.github_runner.private_ip
}

output "iam_role_arn" {
  value = aws_iam_role.runner_role.arn
}

output "iam_instance_profile" {
  value = aws_iam_instance_profile.runner_profile.name
}