variable "environment" {
  description = "Environment name"
  type        = string
}

variable "create_url_function_name" {
  description = "Name of the create URL Lambda function"
  type        = string
}

variable "create_url_invoke_arn" {
  description = "Invoke ARN of the create URL Lambda function"
  type        = string
}

variable "redirect_function_name" {
  description = "Name of the redirect Lambda function"
  type        = string
}

variable "redirect_invoke_arn" {
  description = "Invoke ARN of the redirect Lambda function"
  type        = string
}

variable "get_analytics_function_name" {
  description = "Name of the get analytics Lambda function"
  type        = string
}

variable "get_analytics_invoke_arn" {
  description = "Invoke ARN of the get analytics Lambda function"
  type        = string
}

variable "delete_url_function_name" {
  description = "Name of the delete URL Lambda function"
  type        = string
}

variable "delete_url_invoke_arn" {
  description = "Invoke ARN of the delete URL Lambda function"
  type        = string
}

variable "api_throttle_rate" {
  description = "API Gateway throttle rate (requests per second)"
  type        = number
  default     = 100
}

variable "api_throttle_burst" {
  description = "API Gateway throttle burst limit"
  type        = number
  default     = 200
}

variable "api_quota_limit" {
  description = "Daily API quota limit"
  type        = number
  default     = 10000
}
