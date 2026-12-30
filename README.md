# Terraform AWS Infrastructure - CSYE6225

Infrastructure as Code for cloud-native web application deployment on AWS.

## Author
Aniruddha Chitte

## AWS Accounts
- **DEV:** 516246499586
- **DEMO:** 606531835150

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured with `dev` and `demo` profiles
- Custom AMI built and shared between accounts
- SSL certificates configured in ACM

## Quick Start

### 1. Initialize
```bash
terraform init
```

### 2. Deploy

**DEV Environment:**
```bash
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

**DEMO Environment:**
```bash
terraform plan -var-file="demo.tfvars"
terraform apply -var-file="demo.tfvars"
```

### 3. Destroy
```bash
terraform destroy -var-file="demo.tfvars"
```

## SSL Certificate Setup

### DEV Environment
Use AWS Certificate Manager to request a free certificate for `dev.aniruddha-webapp.me`.

### DEMO Environment  
Import third-party SSL certificate (Namecheap) using AWS CLI:

```bash
aws acm import-certificate \
  --certificate fileb://certificate.crt \
  --private-key fileb://private.key \
  --certificate-chain fileb://ca_bundle.crt \
  --region us-east-1 \
  --profile demo
```

Copy the certificate ARN to `demo.tfvars`:
```hcl
ssl_certificate_arn = "arn:aws:acm:us-east-1:606531835150:certificate/YOUR-CERT-ID"
```

## Resources Created

- **Networking:** VPC, 3 public + 3 private subnets, IGW, route tables
- **Compute:** Auto Scaling Group, Launch Template, Application Load Balancer
- **Database:** RDS PostgreSQL (private subnets, KMS encrypted)
- **Storage:** S3 bucket (KMS encrypted, lifecycle policies)
- **Security:** 4 KMS keys (EC2, RDS, S3, Secrets Manager) with 90-day rotation
- **Secrets:** Database credentials and email config in Secrets Manager
- **Serverless:** SNS topic, Lambda function, DynamoDB tracking table
- **DNS:** Route53 A record pointing to ALB
- **Monitoring:** CloudWatch Agent, Logs, Metrics, Auto Scaling Alarms

## Configuration

Create `dev.tfvars` and `demo.tfvars` with:

```hcl
aws_region           = "us-east-1"
aws_profile          = "demo"
vpc_cidr             = "10.1.0.0/16"
vpc_name             = "aniruddha-demo-vpc"
ami_id               = "ami-xxxxxxxxx"
db_name              = "webapp"
db_user              = "csye6225"
hosted_zone_name     = "demo.aniruddha-webapp.me."
subdomain_name       = "demo.aniruddha-webapp.me"
ssl_certificate_arn  = "arn:aws:acm:us-east-1:606531835150:certificate/xxx"
ses_sender_email     = "noreply@demo.aniruddha-webapp.me"
```

## Testing

```bash
# Health check
curl https://demo.aniruddha-webapp.me/healthz

# Create user (triggers email verification)
curl -X POST https://demo.aniruddha-webapp.me/v1/user \
  -H "Content-Type: application/json" \
  -d '{"username":"test@example.com","password":"Pass123!","first_name":"Test","last_name":"User"}'

# Check Lambda logs
aws logs tail /aws/lambda/aniruddha-demo-vpc-email-verification --follow --region us-east-1 --profile demo
```

## Key Features (Assignment 9)

- ✅ KMS encryption for EC2, RDS, S3, Secrets Manager (90-day rotation)
- ✅ Database password stored in Secrets Manager (instances currently receive it through EC2 user data, not by reading the secret at boot)
- ✅ SNS + Lambda + SES email verification flow
- ✅ DynamoDB duplicate email prevention
- ✅ HTTPS with SSL certificates (ACM)
- ✅ Auto Scaling with instance refresh
- ✅ Terraform format and validation checks on pull requests (GitHub Actions)

## Troubleshooting

**Application logs:**
```bash
ssh ubuntu@<EC2_IP> -i your-key.pem
sudo journalctl -u webapp.service -f
sudo cat /var/log/user-data.log
```

**Check target health:**
```bash
aws elbv2 describe-target-health --target-group-arn <ARN> --region us-east-1 --profile demo
```

**Verify secrets:**
```bash
aws secretsmanager get-secret-value --secret-id aniruddha-demo-vpc-db-password --region us-east-1 --profile demo
```

## Security Notes

- Database credentials are supplied as Terraform variables (not hardcoded), stored in Secrets Manager, and also passed to instances through EC2 user data
- EBS volumes, RDS, S3, and Secrets Manager encrypted with customer-managed KMS keys
- RDS in private subnets only
- Application port (8080) reachable only from the load balancer; SSH (22) is open to all addresses for debugging
- HTTPS enforced with valid SSL certificates