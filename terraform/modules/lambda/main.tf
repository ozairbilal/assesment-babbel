# Lambda Functions for URL Shortener

# IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "${var.environment}-url-shortener-lambda-role"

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
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Lambda Basic Execution Policy
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# DynamoDB Access Policy
resource "aws_iam_role_policy" "dynamodb_access" {
  name = "${var.environment}-url-shortener-dynamodb-access"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem",
          "dynamodb:GetItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]
        Resource = [
          var.urls_table_arn,
          var.analytics_table_arn,
          "${var.analytics_table_arn}/index/*"
        ]
      }
    ]
  })
}

# Lambda Function - Create URL
resource "aws_lambda_function" "create_url" {
  filename         = var.lambda_zip_path
  function_name    = "${var.environment}-url-shortener-create"
  role            = aws_iam_role.lambda_role.arn
  handler         = "handlers/createUrl.handler"
  source_code_hash = filebase64sha256(var.lambda_zip_path)
  runtime         = "nodejs20.x"
  timeout         = var.lambda_timeout
  memory_size     = var.lambda_memory

  environment {
    variables = {
      URLS_TABLE_NAME      = var.urls_table_name
      ANALYTICS_TABLE_NAME = var.analytics_table_name
      BASE_URL             = var.base_url
    }
  }

  tags = {
    Name        = "${var.environment}-url-shortener-create"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Lambda Function - Redirect
resource "aws_lambda_function" "redirect" {
  filename         = var.lambda_zip_path
  function_name    = "${var.environment}-url-shortener-redirect"
  role            = aws_iam_role.lambda_role.arn
  handler         = "handlers/redirect.handler"
  source_code_hash = filebase64sha256(var.lambda_zip_path)
  runtime         = "nodejs20.x"
  timeout         = var.lambda_timeout
  memory_size     = var.lambda_memory

  environment {
    variables = {
      URLS_TABLE_NAME      = var.urls_table_name
      ANALYTICS_TABLE_NAME = var.analytics_table_name
    }
  }

  tags = {
    Name        = "${var.environment}-url-shortener-redirect"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Lambda Function - Get Analytics
resource "aws_lambda_function" "get_analytics" {
  filename         = var.lambda_zip_path
  function_name    = "${var.environment}-url-shortener-analytics"
  role            = aws_iam_role.lambda_role.arn
  handler         = "handlers/getAnalytics.handler"
  source_code_hash = filebase64sha256(var.lambda_zip_path)
  runtime         = "nodejs20.x"
  timeout         = var.lambda_timeout
  memory_size     = var.lambda_memory

  environment {
    variables = {
      URLS_TABLE_NAME      = var.urls_table_name
      ANALYTICS_TABLE_NAME = var.analytics_table_name
    }
  }

  tags = {
    Name        = "${var.environment}-url-shortener-analytics"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Lambda Function - Delete URL
resource "aws_lambda_function" "delete_url" {
  filename         = var.lambda_zip_path
  function_name    = "${var.environment}-url-shortener-delete"
  role            = aws_iam_role.lambda_role.arn
  handler         = "handlers/deleteUrl.handler"
  source_code_hash = filebase64sha256(var.lambda_zip_path)
  runtime         = "nodejs20.x"
  timeout         = var.lambda_timeout
  memory_size     = var.lambda_memory

  environment {
    variables = {
      URLS_TABLE_NAME      = var.urls_table_name
      ANALYTICS_TABLE_NAME = var.analytics_table_name
    }
  }

  tags = {
    Name        = "${var.environment}-url-shortener-delete"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "create_url" {
  name              = "/aws/lambda/${aws_lambda_function.create_url.function_name}"
  retention_in_days = var.log_retention_days

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_cloudwatch_log_group" "redirect" {
  name              = "/aws/lambda/${aws_lambda_function.redirect.function_name}"
  retention_in_days = var.log_retention_days

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_cloudwatch_log_group" "get_analytics" {
  name              = "/aws/lambda/${aws_lambda_function.get_analytics.function_name}"
  retention_in_days = var.log_retention_days

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_cloudwatch_log_group" "delete_url" {
  name              = "/aws/lambda/${aws_lambda_function.delete_url.function_name}"
  retention_in_days = var.log_retention_days

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
