
aws_region         = "us-east-1"
project_name       = "github-runner"

vpc_cidr           = "10.0.0.0/16"
public_subnet_cidr = "10.0.1.0/24"

availability_zone  = "us-east-1a"

instance_type      = "t3.medium"

key_name           = "github-runner-key"

ssh_allowed_cidr   = "YOUR_PUBLIC_IP/32"

user_data_path     = "./scripts/user-data.sh"

root_volume_size   = 30