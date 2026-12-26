terraform {
  backend "s3" {
    bucket = "tammam-github-runner-terraform-state" # Replace with your actual S3 bucket name
    key    = "EKS/terraform.tfstate"
    region = "us-east-1"
  }
}
