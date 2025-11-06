# ============================================
# SES IAM POLICY FOR EMAIL SENDING
# ============================================

# IAM Policy Document for SES
data "aws_iam_policy_document" "ses_send_email" {
  statement {
    sid    = "SendEmail"
    effect = "Allow"

    actions = [
      "ses:SendEmail",
      "ses:SendRawEmail"
    ]

    resources = ["*"]
  }
}

# Create IAM Policy
resource "aws_iam_policy" "ses_send_email" {
  name        = "WebAppSESPolicy-${var.vpc_name}"
  description = "Policy to allow EC2 instances to send emails via SES"
  policy      = data.aws_iam_policy_document.ses_send_email.json

  tags = {
    Name       = "SES Send Email Policy"
    Assignment = "Assignment-08"
  }
}

# Attach SES policy to EC2 role
resource "aws_iam_role_policy_attachment" "ec2_ses_send_email" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ses_send_email.arn
}
