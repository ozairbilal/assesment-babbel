variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "lambda_zip_path" {
  description = "Path to Lambda deployment ZIP file"
  type        = string
  default     = "../../../lambda.zip"
}
