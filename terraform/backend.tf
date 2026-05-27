terraform {
  backend "s3" {
    bucket         = "training-terraform-state"
    key            = "simple-python-service/terraform.tfstate"
    region         = "us-east-2"
    profile        = "TFDeploy"
    encrypt        = true
    use_lockfile   = true
  }
}
