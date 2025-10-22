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
