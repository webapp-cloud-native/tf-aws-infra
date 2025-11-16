# ============================================
# SECRETS MANAGER FOR DATABASE PASSWORD
# ============================================

# Create secret for database password
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.vpc_name}-db-password-v5"
  description             = "RDS database password"
  kms_key_id              = aws_kms_key.secrets.id
  recovery_window_in_days = 7

  tags = {
    Name       = "${var.vpc_name}-db-password"
    Assignment = "Assignment-09"
  }
}

# Store the actual password value in the secret
resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = var.db_user
    password = var.db_password
  })
}

# ============================================
# SECRETS MANAGER FOR EMAIL SERVICE CREDENTIALS (if needed)
# ============================================

# If you have SES credentials to store, create another secret
# For now, SES uses IAM roles, so this might not be needed
# But including it for completeness as per assignment requirements

resource "aws_secretsmanager_secret" "email_service" {
  name                    = "${var.vpc_name}-email-credentials-v5"
  description             = "Email service credentials"
  kms_key_id              = aws_kms_key.secrets.id
  recovery_window_in_days = 7

  tags = {
    Name       = "${var.vpc_name}-email-credentials"
    Assignment = "Assignment-09"
  }
}

resource "aws_secretsmanager_secret_version" "email_service" {
  secret_id = aws_secretsmanager_secret.email_service.id
  secret_string = jsonencode({
    from_email = var.from_email_address
    ses_region = var.aws_region
  })
}
