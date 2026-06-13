#!/bin/bash

set -euo pipefail

# ── Package installation ────────────────────────────────────────────────────
apt-get update -y
apt-get install -y nginx postgresql-client unzip curl nfs-common

# ── AWS CLI v2 ──────────────────────────────────────────────────────────────
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install
rm -rf /tmp/awscliv2.zip /tmp/aws

# ── IMDSv2 instance metadata (fetched once, reused everywhere) ──────────────
IMDS_TOKEN=$(curl -sf -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -sf -H "X-aws-ec2-metadata-token: $IMDS_TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id 2>/dev/null || echo "unknown")

# ── EFS ─────────────────────────────────────────────────────────────────────
EFS_STATUS="FAILED"
EFS_FILE_COUNT="N/A"

echo "Testing EFS connectivity..."

mkdir -p /mnt/efs

if mount -t nfs4 \
    -o nfsvers=4.1 \
    "${efs_id}.efs.${aws_region}.amazonaws.com:/" \
    /mnt/efs 2>/tmp/efs_mount.log; then

  EFS_STATUS="SUCCESS"
  mkdir -p /mnt/efs/infra-demo/shared || true

  cat > /mnt/efs/infra-demo/shared/$(hostname).txt <<EOF
Hostname:    $(hostname)
Instance ID: $INSTANCE_ID
Timestamp:   $(date -u +%Y-%m-%dT%H:%M:%SZ)
EOF
  EFS_FILE_COUNT=$(find /mnt/efs/infra-demo/shared -type f | wc -l) || true
else
  echo "EFS mount failed — see /tmp/efs_mount.log"
fi

# ── DynamoDB ─────────────────────────────────────────────────────────────────
DYNAMO_TABLE="${dynamodb_table_name}"
DYNAMO_STATUS="FAILED"
DYNAMO_ITEM_COUNT="N/A"

echo "Testing DynamoDB connectivity..."

if aws dynamodb put-item \
    --table-name "$DYNAMO_TABLE" \
    --item "{
      \"user_id\":     {\"S\": \"hc-$(hostname)\"},
      \"instance_id\": {\"S\": \"$INSTANCE_ID\"},
      \"last_seen\":   {\"S\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}
    }" \
    --region "${aws_region}" \
    >/tmp/dynamo_test.log 2>&1; then

  DYNAMO_STATUS="SUCCESS"

  DYNAMO_ITEM_COUNT=$(aws dynamodb scan \
    --table-name "$DYNAMO_TABLE" \
    --select COUNT \
    --region "${aws_region}" \
    --query Count \
    --output text 2>/dev/null || echo "N/A")
fi

# ── Web page ──────────────────────────────────────────────────────────────────
cat >/var/www/html/index.html <<HTML
<!DOCTYPE html>
<html>
<head>
    <title>AWS ASG + RDS + DynamoDB + EFS Demo</title>
    <meta http-equiv="refresh" content="30">
</head>
<body style="font-family: Arial; margin: 40px;">
    <h1>Hello World!</h1>

    <h2>EFS Connection Test</h2>
    <p><strong>EFS File System ID:</strong> ${efs_id}</p>
    <p><strong>EFS Status:</strong> $EFS_STATUS</p>
    <p><strong>Total Files in Shared Directory:</strong> $EFS_FILE_COUNT</p>
    <h3>Files Stored in EFS</h3>
    <pre>$(ls -1 /mnt/efs/infra-demo/shared 2>/dev/null || echo "No files found")</pre>
    <pre>$(cat /mnt/efs/infra-demo/shared/*.txt 2>/dev/null || echo "No files found")</pre>

    <hr>

    <h2>DynamoDB Connection Test</h2>
    <p><strong>Table:</strong> $DYNAMO_TABLE</p>
    <p><strong>DynamoDB Status:</strong> $DYNAMO_STATUS</p>
    <p><strong>Total Items (DynamoDB):</strong> $DYNAMO_ITEM_COUNT</p>

    <hr>

    <h2>Instance Information</h2>
    <p><strong>Hostname:</strong> $(hostname)</p>
    <p><strong>Instance ID:</strong> $INSTANCE_ID</p>
    <p><strong>Private IP:</strong> $(hostname -I | awk '{print $1}')</p>
    <p><strong>Time:</strong> $(date)</p>
</body>
</html>
HTML

# ── nginx ─────────────────────────────────────────────────────────────────────
cat >/etc/nginx/sites-available/default <<NGINX
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    root /var/www/html;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }

    location /efs {
        alias /mnt/efs/infra-demo/shared/;
        autoindex on;
    }

    location /health {
        access_log off;
        return 200 'OK';
        add_header Content-Type text/plain;
    }
}
NGINX

systemctl enable nginx
systemctl restart nginx

echo "Bootstrap completed successfully"
