variable "environment" {
  description = "Environment name"
  type        = string
}

variable "lambda_zip_path" {
  description = "Path to Lambda deployment package"
  type        = string
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 10
}

variable "lambda_memory" {
  description = "Lambda function memory in MB"
  type        = number
  default     = 256
}

variable "urls_table_name" {
  description = "Name of the URLs DynamoDB table"
  type        = string
}

variable "urls_table_arn" {
  description = "ARN of the URLs DynamoDB table"
  type        = string
}

variable "analytics_table_name" {
  description = "Name of the Analytics DynamoDB table"
  type        = string
}

variable "analytics_table_arn" {
  description = "ARN of the Analytics DynamoDB table"
  type        = string
}

variable "base_url" {
  description = "Base URL for short links"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}
