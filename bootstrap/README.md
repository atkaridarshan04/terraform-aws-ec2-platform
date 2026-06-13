# Bootstrap

Creates the S3 bucket used for remote Terraform state. Run this **once** before deploying any environment.

## What it creates

- S3 bucket named `tfstate-{random-6-chars}` with versioning enabled and private ACL
- Bucket name is randomised to avoid global naming collisions

## Usage

```bash
cd bootstrap
terraform init
terraform apply
```

Note the output:

```
dev_tfstate_bucket_name = "tfstate-abc123"
```

Then set that bucket name in `environment/dev/backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket = "tfstate-abc123"
    key    = "dev/terraform.tfstate"
    region = "ap-south-1"
  }
}
```

## Notes

- `force_destroy` is commented out — the bucket is protected from accidental deletion while it holds state
- Do not run `terraform destroy` on bootstrap while any environment state is stored in the bucket
