# ============================================
# DYNAMODB TABLE FOR EMAIL TRACKING
# ============================================

resource "aws_dynamodb_table" "email_tracking" {
  name         = "${var.vpc_name}-email-tracking"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "email"

  attribute {
    name = "email"
    type = "S"
  }

  ttl {
    attribute_name = "ttl"
    enabled        = true
  }

  tags = {
    Name       = "${var.vpc_name}-email-tracking"
    Assignment = "Assignment-09"
  }
}

# ============================================
# LAMBDA FUNCTION IAM ROLE
# ============================================

resource "aws_iam_role" "lambda_role" {
  name = "EmailVerificationLambdaRole-${var.vpc_name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name       = "Lambda Execution Role"
    Assignment = "Assignment-09"
  }
}

# ============================================
# LAMBDA IAM POLICIES
# ============================================

# AWS managed policy for Lambda basic execution (CloudWatch Logs)
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Custom policy for Lambda to send emails via SES
data "aws_iam_policy_document" "lambda_ses" {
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

resource "aws_iam_policy" "lambda_ses" {
  name        = "LambdaSESPolicy-${var.vpc_name}"
  description = "Policy to allow Lambda to send emails via SES"
  policy      = data.aws_iam_policy_document.lambda_ses.json

  tags = {
    Name       = "Lambda SES Policy"
    Assignment = "Assignment-09"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_ses" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_ses.arn
}

# Custom policy for Lambda to access DynamoDB
data "aws_iam_policy_document" "lambda_dynamodb" {
  statement {
    sid    = "DynamoDBAccess"
    effect = "Allow"

    actions = [
      "dynamodb:PutItem",
      "dynamodb:GetItem",
      "dynamodb:Query",
      "dynamodb:UpdateItem"
    ]

    resources = [
      aws_dynamodb_table.email_tracking.arn
    ]
  }
}

resource "aws_iam_policy" "lambda_dynamodb" {
  name        = "LambdaDynamoDBPolicy-${var.vpc_name}"
  description = "Policy to allow Lambda to access DynamoDB for email tracking"
  policy      = data.aws_iam_policy_document.lambda_dynamodb.json

  tags = {
    Name       = "Lambda DynamoDB Policy"
    Assignment = "Assignment-09"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_dynamodb" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_dynamodb.arn
}

# ============================================
# LAMBDA FUNCTION
# ============================================

resource "aws_lambda_function" "email_verification" {
  function_name = "${var.vpc_name}-${var.lambda_function_name}"
  role          = aws_iam_role.lambda_role.arn
  handler       = var.lambda_handler
  runtime       = var.lambda_runtime
  timeout       = 30
  memory_size   = 256

  # Placeholder ZIP - will be updated by CI/CD from serverless repo
  filename         = var.lambda_zip_path
  source_code_hash = fileexists(var.lambda_zip_path) ? filebase64sha256(var.lambda_zip_path) : null

  environment {
    variables = {
      DYNAMODB_TABLE_NAME = aws_dynamodb_table.email_tracking.name
      SES_SENDER_EMAIL    = var.ses_sender_email
      DOMAIN_NAME         = var.subdomain_name
    }
  }

  tags = {
    Name       = "${var.vpc_name}-email-verification-lambda"
    Assignment = "Assignment-09"
  }

  # Ignore changes to code since CI/CD will update it
  lifecycle {
    ignore_changes = [
      filename,
      source_code_hash
    ]
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic_execution,
    aws_iam_role_policy_attachment.lambda_ses,
    aws_iam_role_policy_attachment.lambda_dynamodb
  ]
}

# ============================================
# SNS TO LAMBDA INTEGRATION
# ============================================

# SNS Topic Subscription - Lambda triggered by SNS
resource "aws_sns_topic_subscription" "lambda" {
  topic_arn = aws_sns_topic.user_verification.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.email_verification.arn
}

# Permission for SNS to invoke Lambda
resource "aws_lambda_permission" "sns" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.email_verification.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.user_verification.arn
}
