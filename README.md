# Terraform AWS Infrastructure - CSYE6225

Infrastructure as Code for deploying a complete AWS environment including networking, compute, and database resources for the Node.js REST API application.

## Author
Aniruddha Chitte

## AWS Accounts
- **DEV Account:** 516246499586 (Aniruddha-DEV)
- **DEMO Account:** 606531835150 (Aniruddha-DEMO)

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured with profiles (`dev` and `demo`)
- AWS account with appropriate permissions for VPC, EC2, RDS, and IAM resources
- Custom AMI built and shared between DEV and DEMO accounts
- Valid SSL certificate for domain configuration

## Project Structure

```
tf-aws-infra/
├── main.tf                 # Main configuration file
├── variables.tf            # Variable definitions
├── outputs.tf              # Output definitions
├── terraform.tfvars        # Variable values
├── dev.tfvars             # DEV environment variables
├── demo.tfvars            # DEMO environment variables
└── README.md              # This file
```

## Resources Created

### Networking
- **VPC** with custom CIDR block
- **3 Public subnets** across different availability zones
- **3 Private subnets** across different availability zones
- **Internet Gateway** attached to VPC
- **Public Route Table** with route to Internet Gateway (0.0.0.0/0)
- **Private Route Table**
- **Route Table Associations** for all subnets

### Security
- **Application Security Group** for EC2 instances
  - SSH access (port 22)
  - HTTP/HTTPS access (ports 80, 443)
  - Application port access (port 8080)
- **Database Security Group** for RDS instances
  - PostgreSQL access (port 5432) from application security group only

### Compute
- **EC2 Instance** running custom AMI with Node.js application
  - Instance type: t2.micro
  - Automatically configured with user data
  - Health check endpoint: `/healthz`
  - Application accessible via public IP

### Database
- **RDS PostgreSQL Instance**
  - Engine: PostgreSQL
  - Instance class: db.t3.micro
  - Allocated storage: 20 GB
  - Deployed in private subnets
  - Automated backups enabled

### IAM
- **EC2 Instance Role** with appropriate permissions
- **Instance Profile** for EC2 instance

## Usage

### Initialize Terraform
```bash
terraform init
```

### Plan Infrastructure Changes

**For DEV environment:**
```bash
terraform plan -var-file="dev.tfvars"
```

**For DEMO environment:**
```bash
terraform plan -var-file="demo.tfvars"
```

### Apply Infrastructure

**For DEV environment:**
```bash
terraform apply -var-file="dev.tfvars"
```

**For DEMO environment:**
```bash
terraform apply -var-file="demo.tfvars"
```

### Destroy Infrastructure

**For DEV environment:**
```bash
terraform destroy -var-file="dev.tfvars"
```

**For DEMO environment:**
```bash
terraform destroy -var-file="demo.tfvars"
```

## Configuration Variables

Key variables that should be configured in your `.tfvars` files:

- `vpc_cidr` - CIDR block for VPC
- `public_subnet_cidrs` - List of CIDR blocks for public subnets
- `private_subnet_cidrs` - List of CIDR blocks for private subnets
- `ami_id` - Custom AMI ID for EC2 instance
- `db_username` - Database master username
- `db_password` - Database master password (use sensitive variable)
- `db_name` - Database name

## Outputs

After successful deployment, Terraform outputs:

- VPC ID
- Subnet IDs (public and private)
- EC2 instance public IP
- EC2 instance ID
- RDS endpoint
- Security group IDs

## Health Check

After deployment, verify the application is running:

```bash
curl http://<EC2_PUBLIC_IP>:8080/healthz
```

Expected response:
```json
{
  "status": "ok"
}
```

## Troubleshooting

### Common Issues

1. **AMI not found**: Ensure the AMI ID in your tfvars file matches an AMI shared with your account
2. **Database connection issues**: Verify security group rules allow traffic from application to database
3. **Application not accessible**: Check that the application is binding to `0.0.0.0` not `localhost`

### Logs

Check EC2 instance logs:
```bash
ssh -i <key-pair>.pem ubuntu@<EC2_PUBLIC_IP>
sudo journalctl -u webapp.service -f
```

## Security Considerations

- Database credentials should be managed securely (consider AWS Secrets Manager)
- Use secure SSH key pairs for EC2 access
- Restrict security group rules to minimum required access
- Enable encryption for RDS instances in production
- Use private subnets for sensitive resources

## CI/CD Integration

This infrastructure integrates with GitHub Actions workflows for automated deployment:
- AMI building and validation in DEV account
- Cross-account AMI sharing to DEMO account
- Automated infrastructure provisioning

