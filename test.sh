#!/bin/bash
# Run directly on the EC2 instance: sudo bash test.sh
# Validates: AWS CLI, Secrets Manager, RDS connectivity, nginx, CloudWatch agent

set -euo pipefail

# ── Fill these from terraform output ────────────────────────────────────────
DB_HOST_RAW="postgres-db.czq28eieeksn.ap-south-1.rds.amazonaws.com:5432"
DB_SECRET_NAME="ha-rds/db-password"
AWS_REGION="ap-south-1"
DB_NAME="mydb"
DB_USER="myuser"
# ────────────────────────────────────────────────────────────────────────────

PASS=0
FAIL=0

ok()   { echo "  [PASS] $1"; PASS=$((PASS+1)); }
fail() { echo "  [FAIL] $1"; FAIL=$((FAIL+1)); }

echo ""
echo "=== 1. AWS CLI ==="
if aws --version 2>/dev/null; then
  ok "AWS CLI installed"
else
  fail "AWS CLI not found — install it first"
  echo "Aborting: remaining checks depend on AWS CLI."
  exit 1
fi

echo ""
echo "=== 2. IMDSv2 / Instance identity ==="
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)
if [[ "$INSTANCE_ID" == i-* ]]; then
  ok "IMDSv2 reachable — instance: $INSTANCE_ID"
else
  fail "Could not reach IMDSv2 metadata service"
fi

echo ""
echo "=== 3. Secrets Manager ==="
DB_PASS=$(aws secretsmanager get-secret-value \
  --secret-id "$DB_SECRET_NAME" \
  --region "$AWS_REGION" \
  --query SecretString \
  --output text 2>/tmp/sm_err.txt) && \
  ok "Secret '$DB_SECRET_NAME' fetched successfully" || \
  fail "Secrets Manager call failed: $(cat /tmp/sm_err.txt)"

echo ""
echo "=== 4. RDS connectivity ==="
DB_HOST=$(echo "$DB_HOST_RAW" | cut -d':' -f1)
if [[ "$DB_HOST_RAW" == *":"* ]]; then
  DB_PORT=$(echo "$DB_HOST_RAW" | cut -d':' -f2)
else
  DB_PORT="5432"
fi

export PGPASSWORD="$DB_PASS"

if psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
    -c "SELECT 1;" > /tmp/psql_test.log 2>&1; then
  ok "PostgreSQL connection to $DB_HOST:$DB_PORT succeeded"

  # health_check table
  psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
    -c "CREATE TABLE IF NOT EXISTS health_check (
          id SERIAL PRIMARY KEY,
          server_name VARCHAR(100) UNIQUE,
          last_seen TIMESTAMP DEFAULT NOW()
        );" > /dev/null 2>&1 && ok "health_check table exists/created"

  psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
    -c "INSERT INTO health_check (server_name) VALUES ('$(hostname)')
        ON CONFLICT (server_name) DO UPDATE SET last_seen = NOW();" \
    > /dev/null 2>&1 && ok "Upserted hostname into health_check"

  COUNT=$(psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
    -t -c "SELECT COUNT(*) FROM health_check;" | xargs)
  ok "Active servers in health_check: $COUNT"
else
  fail "PostgreSQL connection failed — see /tmp/psql_test.log"
  cat /tmp/psql_test.log
fi

echo ""
echo "=== 5. nginx ==="
if systemctl is-active --quiet nginx; then
  ok "nginx is running"
else
  fail "nginx is NOT running"
fi

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/)
if [[ "$HTTP_CODE" == "200" ]]; then
  ok "nginx serving index.html (HTTP $HTTP_CODE)"
else
  fail "nginx returned HTTP $HTTP_CODE on /"
fi

HEALTH_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/health)
if [[ "$HEALTH_CODE" == "200" ]]; then
  ok "nginx /health endpoint returning 200"
else
  fail "nginx /health returned HTTP $HEALTH_CODE"
fi

echo ""
echo "=== 6. CloudWatch agent ==="
CW_STATUS=$(/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status 2>/dev/null | grep '"status"' | awk -F'"' '{print $4}')
if [[ "$CW_STATUS" == "running" ]]; then
  ok "CloudWatch agent is running"
else
  fail "CloudWatch agent status: '${CW_STATUS:-unknown}'"
fi

echo ""
echo "=== 7. SSM agent ==="
if systemctl is-active --quiet snap.amazon-ssm-agent.amazon-ssm-agent 2>/dev/null || \
   systemctl is-active --quiet amazon-ssm-agent 2>/dev/null; then
  ok "SSM agent is running"
else
  fail "SSM agent is NOT running"
fi

echo ""
echo "=== 8. CloudWatch log shipping ==="

# cwagent must be in adm group to read nginx logs and syslog (root:adm 640)
if id cwagent 2>/dev/null | grep -q '\badm\b'; then
  ok "cwagent is in the adm group"
else
  fail "cwagent is NOT in the adm group — log files will be unreadable"
fi

# Log files must exist before the agent starts — agent skips missing files
for f in /var/log/nginx/access.log /var/log/nginx/error.log /var/log/syslog; do
  if [[ -f "$f" ]]; then
    ok "Log file exists: $f"
  else
    fail "Log file missing: $f"
  fi
done

# Agent config must reference the log files (confirms SSM config was applied)
CW_TOML="/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.toml"
if [[ -f "$CW_TOML" ]]; then
  if grep -q "nginx" "$CW_TOML" 2>/dev/null; then
    ok "Agent config contains nginx log paths"
  else
    fail "Agent config missing nginx log paths — fetch-config may not have run"
  fi
  if grep -q "syslog" "$CW_TOML" 2>/dev/null; then
    ok "Agent config contains syslog path"
  else
    fail "Agent config missing syslog path — fetch-config may not have run"
  fi
else
  fail "Agent toml config not found at $CW_TOML — agent never configured"
fi

# Generate a test nginx request so access log is non-empty
curl -s http://localhost/ > /dev/null
sleep 2
if [[ -s /var/log/nginx/access.log ]]; then
  ok "nginx access.log is non-empty (agent has data to ship)"
else
  fail "nginx access.log is empty — no data to ship yet"
fi

echo ""
echo "──────────────────────────────────────"
echo "  Results: $PASS passed, $FAIL failed"
echo "──────────────────────────────────────"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
