variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
}

variable "aws_profile" {
  description = "AWS CLI profile to use for authentication"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "vpc_name" {
  description = "Name tag for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "List of availability zones for subnet placement"
  type        = list(string)
}

variable "ami_id" {
  description = "Custom AMI ID for EC2 instances"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "SSH key pair name for EC2 instance access (optional)"
  type        = string
  default     = ""
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_user" {
  description = "Database username"
  type        = string
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}
variable "environment" {
  description = "Environment name (dev, demo, prod)"
  type        = string
  default     = "demo"
}

# ============================================
# ROUTE53 VARIABLES
# ============================================

variable "hosted_zone_name" {
  description = "Route53 hosted zone name (e.g., dev.aniruddha-webapp.me)"
  type        = string
}

variable "subdomain_name" {
  description = "Subdomain name for the application (e.g., dev.aniruddha-webapp.me)"
  type        = string
}

variable "from_email_address" {
  description = "Email address to send verification emails from"
  type        = string
  default     = "noreply@demo.aniruddha-webapp.me"
}

# ============================================
# LAMBDA CONFIGURATION VARIABLES
# ============================================

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "email-verification"
}

variable "lambda_runtime" {
  description = "Runtime for Lambda function"
  type        = string
  default     = "nodejs20.x"
}

variable "lambda_handler" {
  description = "Handler for Lambda function"
  type        = string
  default     = "index.handler"
}

variable "lambda_zip_path" {
  description = "Path to Lambda function ZIP file"
  type        = string
  default     = "./lambda-function.zip"
}

variable "ses_sender_email" {
  description = "Email address verified in SES to send verification emails"
  type        = string
}
