# ============================================
# S3 BUCKET FOR IMAGE STORAGE (Assignment 6)
# ============================================
# This file contains S3 bucket configuration for storing product images

# Generate random UUID for bucket name
resource "random_uuid" "s3_bucket_name" {
}

# Create S3 bucket with UUID name
resource "aws_s3_bucket" "image_storage" {
  bucket = random_uuid.s3_bucket_name.result

  # Allow Terraform to destroy bucket even if not empty
  force_destroy = true

  tags = {
    Name        = "Image Storage Bucket"
    Environment = var.vpc_name
    Purpose     = "Product Image Storage"
    Assignment  = "Assignment-06"
  }
}

# Block all public access to S3 bucket
resource "aws_s3_bucket_public_access_block" "image_storage" {
  bucket = aws_s3_bucket.image_storage.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable default encryption for S3 bucket (AES-256)
resource "aws_s3_bucket_server_side_encryption_configuration" "image_storage" {
  bucket = aws_s3_bucket.image_storage.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3.arn
    }
  }
}

# Lifecycle policy: Transition to STANDARD_IA after 30 days
resource "aws_s3_bucket_lifecycle_configuration" "image_storage" {
  bucket = aws_s3_bucket.image_storage.id

  rule {
    id     = "transition-to-standard-ia"
    status = "Enabled"

    filter {
      prefix = "" # Apply to all objects
    }

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}

# Enable versioning (recommended for data protection)
resource "aws_s3_bucket_versioning" "image_storage" {
  bucket = aws_s3_bucket.image_storage.id

  versioning_configuration {
    status = "Enabled"
  }
}
