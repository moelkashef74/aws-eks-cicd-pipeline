terraform {
  backend "s3" {
    bucket       = "terraform-state-s3-2811"
    key          = "terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}

