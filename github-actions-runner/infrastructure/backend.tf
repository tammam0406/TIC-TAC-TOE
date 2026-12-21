terraform {
  backend "s3" {
    bucket       = "tammam-github-runner-terraform-state"
    key          = "github-runner/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}