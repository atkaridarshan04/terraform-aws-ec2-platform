module "efs" {
  source  = "terraform-aws-modules/efs/aws"
  version = "~> 2.0"

  name           = "my-efs"
  creation_token = "my-efs-token"
  encrypted      = true

  attach_policy            = false
  deny_nonsecure_transport = false

  lifecycle_policy = {
    transition_to_ia                    = "AFTER_30_DAYS"
    transition_to_primary_storage_class = "AFTER_1_ACCESS"
  }

  create_security_group = false # managed by the security group module

  mount_targets = {
    for idx, subnet_id in var.private_subnets :
    var.azs[idx] => {
      subnet_id = subnet_id

      security_groups = [
        var.efs_sg_id
      ]
    }
  }

  # Access Points
  access_points = {
    infra_demo = {
      root_directory = {
        path = "/infra-demo"

        creation_info = {
          owner_uid   = 1000
          owner_gid   = 1000
          permissions = "755"
        }
      }

      posix_user = {
        uid = 1000
        gid = 1000
      }
    }
  }

  # Replication configuration
  # create_replication_configuration = true
  # replication_configuration_destination = {
  #   region = "ap-south-2" # Replication destination region
  # }

  enable_backup_policy = true

  tags = var.tags
}
