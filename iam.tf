# ============================================
# IAM ROLE FOR EC2 INSTANCE
# ============================================

# IAM role for EC2 instances
resource "aws_iam_role" "ec2_role" {
  name = "WebAppEC2Role-${var.vpc_name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "EC2 Instance Role"
  }
}

# IAM instance profile for EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "WebAppEC2Profile-${var.vpc_name}"
  role = aws_iam_role.ec2_role.name

  tags = {
    Name = "EC2 Instance Profile"
  }
}

# Attach CloudWatch policy (for logs)
resource "aws_iam_role_policy_attachment" "cloudwatch_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# IAM Policy for Secrets Manager access
data "aws_iam_policy_document" "secrets_manager" {
  statement {
    sid    = "ReadSecrets"
    effect = "Allow"

    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]

    resources = [
      aws_secretsmanager_secret.db_password.arn,
      aws_secretsmanager_secret.email_service.arn
    ]
  }

  statement {
    sid    = "DecryptSecrets"
    effect = "Allow"

    actions = [
      "kms:Decrypt",
      "kms:DescribeKey"
    ]

    resources = [
      aws_kms_key.secrets.arn
    ]
  }
}

resource "aws_iam_policy" "secrets_manager" {
  name        = "WebAppSecretsManagerPolicy-${var.vpc_name}"
  description = "Policy to allow EC2 instances to read secrets"
  policy      = data.aws_iam_policy_document.secrets_manager.json

  tags = {
    Name       = "Secrets Manager Access Policy"
    Assignment = "Assignment-09"
  }
}

# Attach Secrets Manager policy to EC2 role
resource "aws_iam_role_policy_attachment" "ec2_secrets_manager" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.secrets_manager.arn
}
