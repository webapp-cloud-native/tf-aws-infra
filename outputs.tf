output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = aws_subnet.private[*].id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}


# ============================================
# LOAD BALANCER OUTPUTS
# ============================================

output "load_balancer_dns" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.application.dns_name
}

output "load_balancer_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.application.arn
}

output "load_balancer_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.application.zone_id
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.application.arn
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.application.name
}

output "application_url" {
  description = "URL to access the web application"
  value       = "http://${var.subdomain_name}/"
}

output "route53_record_name" {
  description = "Route53 record name"
  value       = aws_route53_record.application.name
}




output "application_security_group_id" {
  description = "ID of the application security group"
  value       = aws_security_group.application.id
}



# ============================================
# S3 BUCKET OUTPUTS (Assignment 6)
# ============================================

output "s3_bucket_name" {
  description = "Name of the S3 bucket for image storage"
  value       = aws_s3_bucket.image_storage.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.image_storage.arn
}

output "s3_bucket_region" {
  description = "Region of the S3 bucket"
  value       = aws_s3_bucket.image_storage.region
}

# ============================================
# RDS OUTPUTS
# ============================================

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
}

output "rds_address" {
  description = "RDS instance address"
  value       = aws_db_instance.main.address
}

# SNS Topic ARN for user verification
output "sns_topic_arn" {
  description = "ARN of the SNS topic for user verification"
  value       = aws_sns_topic.user_verification.arn
}
# ============================================
# LAMBDA AND SNS OUTPUTS
# ============================================

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.email_verification.arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.email_verification.function_name
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB table for email tracking"
  value       = aws_dynamodb_table.email_tracking.name
}