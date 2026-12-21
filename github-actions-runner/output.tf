output "instance_id" {
  value = aws_instance.ec2_runner.id
}

output "public_ip" {
  value = aws_instance.ec2_runner.public_ip
}

output "private_ip" {
  value = aws_instance.ec2_runner.private_ip
}

output "ssh_command" {
  value = "ssh ubuntu@${aws_instance.ec2_runner.public_ip}"
}
