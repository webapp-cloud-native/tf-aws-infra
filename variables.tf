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
variable "hosted_zone_id" {
  description = "Route53 hosted zone ID"
  type        = string
}
variable "subdomain_name" {
  description = "Subdomain name for the application (e.g., dev.aniruddha-webapp.me)"
  type        = string
}

# ============================================
# AUTO SCALING VARIABLES
# ============================================

variable "asg_min_size" {
  description = "Minimum number of instances in Auto Scaling Group"
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Maximum number of instances in Auto Scaling Group"
  type        = number
  default     = 5
}

variable "asg_desired_capacity" {
  description = "Desired number of instances in Auto Scaling Group"
  type        = number
  default     = 1
}

variable "asg_health_check_grace_period" {
  description = "Time (in seconds) after instance comes into service before checking health"
  type        = number
  default     = 300
}

variable "scale_up_threshold" {
  description = "CPU percentage threshold to trigger scale up"
  type        = number
  default     = 7
}

variable "scale_down_threshold" {
  description = "CPU percentage threshold to trigger scale down"
  type        = number
  default     = 3
}

# ============================================
# LAMBDA VARIABLES
# ============================================

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "email-verification"
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "nodejs20.x"
}

variable "lambda_handler" {
  description = "Lambda handler"
  type        = string
  default     = "index.handler"
}

variable "lambda_zip_path" {
  description = "Path to Lambda deployment package"
  type        = string
  default     = "./lambda-function.zip"
}

# ============================================
# SES VARIABLES
# ============================================

variable "ses_sender_email" {
  description = "Verified SES sender email address"
  type        = string
}

# This is already in your code, keep it
variable "from_email_address" {
  description = "From email address for application emails"
  type        = string
  default     = ""
}

variable "ssl_certificate_arn" {
  description = "ARN of SSL certificate in ACM"
  type        = string
  default     = ""
}
