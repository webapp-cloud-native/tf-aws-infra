#!/bin/bash
set -e
exec > >(tee /var/log/user-data.log) 2>&1

echo "=== Starting User Data Script ==="
echo "Timestamp: $(date)"

# jq is now PRE-INSTALLED in the AMI, no need to install here!

# Retrieve database password from Secrets Manager
echo "Retrieving database credentials from Secrets Manager..."
DB_SECRET=$(aws secretsmanager get-secret-value \
    --secret-id ${secrets_manager_db_secret_arn} \
    --region ${aws_region} \
    --query SecretString \
    --output text)

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to retrieve secret from Secrets Manager"
    exit 1
fi

DB_PASSWORD=$(echo "$DB_SECRET" | jq -r '.password')

if [ -z "$DB_PASSWORD" ] || [ "$DB_PASSWORD" = "null" ]; then
    echo "ERROR: Failed to extract password from secret"
    exit 1
fi

echo "Successfully retrieved database credentials from Secrets Manager"

# Update environment file
echo "Configuring environment variables..."
cat > /opt/csye6225/.env << ENVEOF
NODE_ENV=production
PORT=8080
DB_HOST=${db_host}
DB_PORT=${db_port}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=$DB_PASSWORD
AWS_REGION=${aws_region}
S3_BUCKET_NAME=${s3_bucket_name}
FROM_EMAIL=${from_email_address}
SNS_TOPIC_ARN=${sns_topic_arn}
SES_REGION=${aws_region}
STATSD_HOST=localhost
STATSD_PORT=8125
LOG_LEVEL=info
LOG_DIR=/var/log/webapp
ENVEOF

sudo chown csye6225:csye6225 /opt/csye6225/.env
sudo chmod 600 /opt/csye6225/.env

echo "Environment configuration complete"

# Wait for RDS
echo "Waiting for RDS instance to be ready..."
until nc -z ${db_host} ${db_port}; do
  echo "Waiting for database connection..."
  sleep 5
done
echo "RDS is ready!"

# Configure CloudWatch Agent
echo "Configuring CloudWatch Agent..."
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/cloudwatch-config.json

sleep 3
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a query -m ec2 -c default -s

echo "CloudWatch Agent configured and started"

# Restart webapp service
echo "Starting webapp service..."
sudo systemctl daemon-reload
sudo systemctl restart webapp.service
sudo systemctl enable webapp.service

sleep 5
sudo systemctl status webapp.service --no-pager

echo "=== User Data Script Complete ==="