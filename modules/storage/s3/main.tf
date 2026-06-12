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