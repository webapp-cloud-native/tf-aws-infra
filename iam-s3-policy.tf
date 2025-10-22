# ============================================
# IAM POLICIES FOR S3 ACCESS (Assignment 6)
# ============================================
# This file contains IAM policy for EC2 to access S3 bucket

# IAM policy document for S3 access
data "aws_iam_policy_document" "s3_access" {
  # Allow EC2 to list bucket contents
  statement {
    sid    = "ListBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]

    resources = [
      aws_s3_bucket.image_storage.arn
    ]
  }

  # Allow EC2 to read, write, and delete objects
  statement {
    sid    = "ObjectAccess"
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObjectAcl"
    ]

    resources = [
      "${aws_s3_bucket.image_storage.arn}/*"
    ]
  }
}

# Create IAM policy for S3 access
resource "aws_iam_policy" "s3_access" {
  name        = "WebAppS3AccessPolicy-${var.vpc_name}"
  description = "Policy to allow EC2 instances to access S3 bucket for image storage"
  policy      = data.aws_iam_policy_document.s3_access.json

  tags = {
    Name       = "S3 Access Policy"
    Assignment = "Assignment-06"
  }
}

# Attach S3 access policy to existing EC2 IAM role
resource "aws_iam_role_policy_attachment" "ec2_s3_access" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.s3_access.arn
}