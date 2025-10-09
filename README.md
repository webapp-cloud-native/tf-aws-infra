# Terraform AWS Infrastructure - CSYE6225

Infrastructure as Code for AWS networking resources using Terraform.

## Author
Aniruddha Chitte

## AWS Accounts
- **DEV Account:** 516246499586 (Aniruddha-DEV)
- **DEMO Account:** 606531835150 (Aniruddha-DEMO)

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured with profiles (`dev` and `demo`)
- AWS account with appropriate permissions

## Resources Created

- **VPC** with custom CIDR block
- **3 Public subnets** across different availability zones
- **3 Private subnets** across different availability zones
- **Internet Gateway** attached to VPC
- **Public Route Table** with route to Internet Gateway
- **Private Route Table**
- **Route Table Associations** for all subnets

## Usage

### Initialize Terraform for the Demo
```bash
terraform init