terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "ap-south-1"
}

# -------------------------------------
# Generate a 6-Character Random Suffix
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

module "dev_s3_bucket" {
  source = "terraform-aws-modules/s3-bucket/aws"

  bucket = "tfstate-${random_string.suffix.result}"
  acl    = "private"

  control_object_ownership = true
  object_ownership         = "ObjectWriter"

  # Allow deletion of non-empty bucket
  # force_destroy = true

  versioning = {
    enabled = true
  }
}


# ------------------------------------
output "dev_tfstate_bucket_name" {
  description = "Dev Env Terraform State file Bucket name"
  value       = module.dev_s3_bucket.s3_bucket_id # Gives Bucket Name
}
