terraform {
  backend "s3" {
    bucket       = "tfstate-dev-d7nxuz"
    key          = "dev/terraform.tfstate" # Dev Env
    # key        = "prod/terraform.tfstate" # Prod Env
    region       = "ap-south-1"
    use_lockfile = true
    encrypt      = true
  }
}
