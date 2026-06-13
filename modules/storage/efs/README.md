# storage/efs

EFS filesystem with mount targets in each private subnet AZ and an `infra-demo` access point.

## How it works

See [`docs/efs.md`](../../../docs/efs.md) for a full explanation of the SG chain, AZ-to-mount-target mapping, and access point behaviour.

## Resources

- EFS filesystem (encrypted at rest, lifecycle: IA after 30 days, back to primary after 1 access)
- One mount target per private subnet (one per AZ), each attached to `efs-sg`
- `infra-demo` access point — pre-creates `/infra-demo` on the filesystem (uid/gid 1000, `755`)
- Backup policy enabled

## Mount targets

The module creates one mount target per AZ by iterating over `private_subnets`:

```hcl
mount_targets = {
  for idx, subnet_id in var.private_subnets :
  var.azs[idx] => {
    subnet_id       = subnet_id
    security_groups = [var.efs_sg_id]
  }
}
```

EC2 instances mount via the regional DNS name (`${efs_id}.efs.${region}.amazonaws.com`), which resolves to the mount target in the instance's own AZ automatically.

## Inputs

| Variable         | Description                               |
|------------------|-------------------------------------------|
| `azs`            | List of AZs (must match `private_subnets`)|
| `private_subnets`| Private subnet IDs for mount targets      |
| `efs_sg_id`      | EFS security group ID (NFS/2049)          |
| `tags`           | Tags for all resources                    |

## Outputs

`id`, `arn`, `mount_targets`, `access_points`
