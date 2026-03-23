terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Uncomment and configure S3 backend for remote state storage (recommended for production)
  # backend "s3" {
  #   bucket = "your-terraform-state-bucket"
  #   key    = "url-shortener/dev/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "url-shortener"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}

# Database Module
module "database" {
  source = "../../modules/database"

  environment                    = "dev"
  billing_mode                   = "PAY_PER_REQUEST"
  enable_point_in_time_recovery = false
}

# Lambda Module
module "lambda" {
  source = "../../modules/lambda"

  environment          = "dev"
  lambda_zip_path      = var.lambda_zip_path
  lambda_timeout       = 10
  lambda_memory        = 256
  urls_table_name      = module.database.urls_table_name
  urls_table_arn       = module.database.urls_table_arn
  analytics_table_name = module.database.analytics_table_name
  analytics_table_arn  = module.database.analytics_table_arn
  base_url             = "https://example.com/dev" # Will be updated after API Gateway creation
  log_retention_days   = 7
}

# API Gateway Module
module "api" {
  source = "../../modules/api"

  environment                  = "dev"
  create_url_function_name     = module.lambda.create_url_function_name
  create_url_invoke_arn        = module.lambda.create_url_invoke_arn
  redirect_function_name       = module.lambda.redirect_function_name
  redirect_invoke_arn          = module.lambda.redirect_invoke_arn
  get_analytics_function_name  = module.lambda.get_analytics_function_name
  get_analytics_invoke_arn     = module.lambda.get_analytics_invoke_arn
  delete_url_function_name     = module.lambda.delete_url_function_name
  delete_url_invoke_arn        = module.lambda.delete_url_invoke_arn
  api_throttle_rate            = 100
  api_throttle_burst           = 200
  api_quota_limit              = 10000
}

# WAF Module
module "waf" {
  source = "../../modules/waf"

  environment     = "dev"
  api_gateway_arn = "arn:aws:apigateway:${var.aws_region}::/restapis/${module.api.api_gateway_id}/stages/dev"
  rate_limit      = 1000
}

# Monitoring Module
module "monitoring" {
  source = "../../modules/monitoring"

  environment = "dev"
  aws_region  = var.aws_region
  lambda_function_names = [
    module.lambda.create_url_function_name,
    module.lambda.redirect_function_name,
    module.lambda.get_analytics_function_name,
    module.lambda.delete_url_function_name
  ]
  api_name = "dev-url-shortener-api"
  dynamodb_table_names = [
    module.database.urls_table_name,
    module.database.analytics_table_name
  ]
}
