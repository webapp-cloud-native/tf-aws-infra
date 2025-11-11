# ============================================
# SNS TOPIC FOR USER VERIFICATION
# ============================================

resource "aws_sns_topic" "user_verification" {
  name         = "${var.vpc_name}-user-verification"
  display_name = "User Email Verification Topic"

  tags = {
    Name       = "${var.vpc_name}-user-verification-topic"
    Assignment = "Assignment-09"
  }
}

# SNS Topic Policy - Allow EC2 instances to publish
resource "aws_sns_topic_policy" "user_verification" {
  arn = aws_sns_topic.user_verification.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEC2Publish"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.ec2_role.arn
        }
        Action = [
          "SNS:Publish"
        ]
        Resource = aws_sns_topic.user_verification.arn
      }
    ]
  })
}
