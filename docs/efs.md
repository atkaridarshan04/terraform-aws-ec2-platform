# EFS: How It Works in This Stack

## Overview

Amazon EFS is a managed NFS file system. Unlike EBS (attached to one instance) or S3 (object API), EFS presents a standard POSIX filesystem that multiple EC2 instances can mount simultaneously over the network. All ASG instances share the same files in real time.

---

## How the Pieces Connect

```
                        VPC (10.0.0.0/16)
                               │
           ┌───────────────────┴───────────────────┐
           │  ap-south-1a                          │  ap-south-1b
           │                                       │
           │  private-subnet-1a                    │  private-subnet-1b
           │  ┌──────────────┐                     │  ┌──────────────┐
           │  │  EC2 (ASG)   │                     │  │  EC2 (ASG)   │
           │  │  [app-sg]    │                     │  │  [app-sg]    │
           │  └──────┬───────┘                     │  └──────┬───────┘
           │         │ NFS (TCP 2049)               │         │ NFS (TCP 2049)
           │  ┌──────▼───────┐                     │  ┌──────▼───────┐
           │  │ EFS Mount    │                     │  │ EFS Mount    │
           │  │ Target AZ-a  │                     │  │ Target AZ-b  │
           │  │  [efs-sg]    │                     │  │  [efs-sg]    │
           │  └──────┬───────┘                     │  └──────┬───────┘
           └─────────┼─────────────────────────────┴─────────┘
                     └──────────────┐
                                    ▼
                           EFS File System
                           (fs-xxxxxxxx)
                           /
                           └── infra-demo/         ← created by access point
                               └── shared/
                                   ├── ip-10-0-1-5.txt
                                   └── ip-10-0-2-8.txt
```

### Security Group Chain

```
app-sg  ──(TCP 2049 ingress)──►  efs-sg  (attached to each mount target)
```

- `app-sg` is attached to every EC2 instance in the ASG.
- `efs-sg` is attached to each EFS **mount target** (one per AZ).
- The `efs-sg` ingress rule only allows port 2049 from `app-sg` — no direct internet access.
- EC2 egress is unrestricted (`0.0.0.0/0`) so instances can initiate the NFS connection.

### Mount Targets — One Per AZ

The EFS module creates one mount target per private subnet:

```hcl
mount_targets = {
  for idx, subnet_id in var.private_subnets :
  var.azs[idx] => {
    subnet_id       = subnet_id
    security_groups = [var.efs_sg_id]
  }
}
```

Each mount target gets a private IP in its subnet. When an EC2 instance mounts EFS, it connects to the mount target **in its own AZ** — keeping traffic local to the AZ and avoiding cross-AZ data transfer charges.

The DNS name `${efs_id}.efs.${region}.amazonaws.com` automatically resolves to the mount target in the instance's AZ via Route 53.

---

## Access Point: infra-demo

### What it does

An EFS access point is a named entry point into the filesystem with enforced POSIX identity and a chrooted root directory.

```hcl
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
```

This means:
- EFS automatically creates the `/infra-demo` directory on first use (owned by uid/gid 1000).
- Any process using this access point sees `/infra-demo` as its filesystem root — it cannot traverse above it.
- All writes are attributed to uid/gid 1000, regardless of the calling process's actual uid.

### How This Stack Uses It (Current Setup)

This stack currently mounts the **EFS root** (not the access point) at `/mnt/efs`:

```bash
mount -t nfs4 -o nfsvers=4.1 \
  ${efs_id}.efs.${region}.amazonaws.com:/ \
  /mnt/efs
```

Because the access point pre-creates `/infra-demo`, the directory is available at `/mnt/efs/infra-demo/` immediately after mount. Files are written to `/mnt/efs/infra-demo/shared/`.

The access point exists as infrastructure but is not enforced on the mount. The root mount gives full filesystem access — appropriate for an admin/demo scenario. See the next section for when to enforce it.

---

## Alternative: Mounting via the Access Point

Instead of mounting the root, you can mount using the access point ID. This enforces the chroot and POSIX identity at the NFS level.

### How the mount changes

```bash
# Root mount (current — full filesystem access)
mount -t nfs4 -o nfsvers=4.1 \
  ${efs_id}.efs.${region}.amazonaws.com:/ \
  /mnt/efs

# Access point mount (enforced — /infra-demo becomes /)
mount -t nfs4 -o nfsvers=4.1,accesspoint=${access_point_id} \
  ${efs_id}.efs.${region}.amazonaws.com:/ \
  /mnt/efs/infra-demo
```

With the access point mount, `/mnt/efs/infra-demo` on the EC2 instance maps directly to `/infra-demo` on EFS — it appears as the root. Shared files would then live at `/mnt/efs/infra-demo/shared/` (same local path, different backing path on EFS).

### What you'd need to change

**1. Pass the access point ID out of the EFS module**

`modules/storage/efs/output.tf` already outputs `access_points` (the full map). You'd add a convenience output:

```hcl
output "infra_demo_access_point_id" {
  value = module.efs.access_points["infra_demo"].id
}
```

**2. Pass it through to ASG → user_data**

In `modules/storage/efs/variable.tf` — no change needed, the output handles it.

In `environment/dev/main.tf`, pass to ASG:
```hcl
module "asg" {
  ...
  efs_access_point_id = module.efs.infra_demo_access_point_id
}
```

In `modules/compute/asg/variable.tf`, add:
```hcl
variable "efs_access_point_id" {
  type        = string
  description = "EFS access point ID for the infra-demo path"
}
```

In `modules/compute/asg/main.tf`, add to `templatefile(...)`:
```hcl
efs_access_point_id = var.efs_access_point_id
```

**3. Update `user_data.tpl`**

```bash
mkdir -p /mnt/efs/infra-demo

mount -t nfs4 \
  -o nfsvers=4.1,accesspoint=${efs_access_point_id} \
  "${efs_id}.efs.${aws_region}.amazonaws.com:/" \
  /mnt/efs/infra-demo
```

Everything under `/mnt/efs/infra-demo/shared/` stays the same — only the mount command changes.

**4. IAM: add `elasticfilesystem:ClientMount` + `ClientWrite`**

Access point mounts require explicit IAM actions when EFS IAM authorization is enabled. Add to the EC2 role in `modules/security/iam/main.tf`:

```hcl
resource "aws_iam_role_policy" "efs_access" {
  name = "efs-access"
  role = module.ec2_iam_role.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "elasticfilesystem:ClientMount",
        "elasticfilesystem:ClientWrite"
      ]
      Resource = var.efs_arn
      Condition = {
        StringEquals = {
          "elasticfilesystem:AccessPointArn" = var.efs_access_point_arn
        }
      }
    }]
  })
}
```

> Note: IAM authorization on EFS is opt-in. If `iam = "disabled"` (the default), the mount works with just the security group and no IAM policy is needed. The policy above is only required if you enable `iam = "enabled"` in the EFS resource.

---

## Adding More Access Points (Other Folders)

To add a second access point (e.g., `/logs`):

**1. In `modules/storage/efs/main.tf`**, add to `access_points`:

```hcl
access_points = {
  infra_demo = { ... }   # existing

  logs = {
    root_directory = {
      path = "/logs"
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
```

**2.** Expose the new access point ID in `output.tf`.

**3.** Pass it to user_data and mount at a separate local path, e.g., `/mnt/efs/logs`.

Each access point is independently mounted — you can have multiple mounts from the same EFS filesystem on the same instance.

---

## Module Location

```
modules/storage/efs/
├── main.tf      # EFS filesystem, mount targets (one per AZ), access point
├── variable.tf  # tags, azs, private_subnets, efs_sg_id
└── output.tf    # id, arn, mount_targets, access_points
```

## Terraform Outputs Available

```bash
terraform output -json | jq '.mount_targets'   # mount target IPs per AZ
terraform output -json | jq '.access_points'   # access point IDs and ARNs
```
