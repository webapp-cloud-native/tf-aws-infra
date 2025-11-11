#!/bin/bash
set -e
exec > >(tee /var/log/user-data.log) 2>&1

echo "=== Starting User Data Script ==="
echo "Timestamp: $(date)"

# Update environment file with RDS and S3 configuration
echo "Configuring environment variables..."
cat >> /opt/csye6225/.env << 'ENVEOF'
NODE_ENV=production
PORT=8080
DB_HOST=${db_host}
DB_PORT=${db_port}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=${db_password}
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

# Set proper permissions
sudo chown csye6225:csye6225 /opt/csye6225/.env
sudo chmod 600 /opt/csye6225/.env

echo "Environment configuration complete"

# Wait for RDS to be available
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

# Verify CloudWatch Agent is running
sleep 3
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a query -m ec2 -c default -s

echo "CloudWatch Agent configured and started"

# Restart webapp service
echo "Starting webapp service..."
sudo systemctl daemon-reload
sudo systemctl restart webapp.service
sudo systemctl enable webapp.service

# Verify service is running
sleep 5
sudo systemctl status webapp.service --no-pager

echo "=== User Data Script Complete ==="