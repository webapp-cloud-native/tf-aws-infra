# ============================================
# IAM POLICY FOR SNS PUBLISH (Assignment 9)
# ============================================

# IAM policy document for SNS publish access
data "aws_iam_policy_document" "sns_publish" {
  statement {
    sid    = "AllowSNSPublish"
    effect = "Allow"

    actions = [
      "sns:Publish"
    ]

    resources = [
      aws_sns_topic.user_verification.arn
    ]
  }
}

# Create IAM policy for SNS publish
resource "aws_iam_policy" "sns_publish" {
  name        = "WebAppSNSPublishPolicy-${var.vpc_name}"
  description = "Policy to allow EC2 instances to publish to SNS topic for user verification"
  policy      = data.aws_iam_policy_document.sns_publish.json

  tags = {
    Name       = "SNS Publish Policy"
    Assignment = "Assignment-09"
  }
}

# Attach SNS publish policy to existing EC2 IAM role
resource "aws_iam_role_policy_attachment" "ec2_sns_publish" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.sns_publish.arn
}