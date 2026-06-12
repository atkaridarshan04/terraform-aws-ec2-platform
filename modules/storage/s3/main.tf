# WAF logs bucket
# WAFv2 logging requires the bucket name to start with "aws-waf-logs-"
module "s3_bucket_for_waf_logs" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.14.0"

  bucket        = var.waf_log_bucket
  force_destroy = true

  control_object_ownership = true
  object_ownership         = "BucketOwnerPreferred"

  # WAF log delivery is done via Firehose/direct — block public access
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  # lifecycle_rule = [
  #   {
  #     id      = "expire-waf-logs"
  #     enabled = true
  #     expiration = {
  #       days = 90
  #     }
  #     abort_incomplete_multipart_upload_days = 7
  #   }
  # ]

  tags = var.tags
}

module "s3_bucket_for_alb_logs" {
  source = "terraform-aws-modules/s3-bucket/aws"
  version = "5.14.0"

  bucket = var.alb_log_bucket

  # Allow deletion of non-empty bucket
  force_destroy = true

  control_object_ownership = true
  object_ownership         = "ObjectWriter"

  attach_elb_log_delivery_policy = true  # Required for ALB logs
  attach_lb_log_delivery_policy  = true  # Required for ALB/NLB logs

  # lifecycle_rule = [
  #   {
  #     id      = "expire-old-logs"
  #     enabled = true

  #     filter = {
  #       prefix = "expire-old-logs/"
  #     }

  #     # Expire logs after 90 days
  #     expiration = {
  #       days = 90
  #     }

  #     # Clean up incomplete multipart uploads to save space
  #     abort_incomplete_multipart_upload_days = 7
  #   }
  # ]
}