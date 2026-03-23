variable "environment" {
  description = "Environment name"
  type        = string
}

variable "api_gateway_arn" {
  description = "ARN of the API Gateway stage"
  type        = string
}

variable "rate_limit" {
  description = "Rate limit for requests per 5 minutes"
  type        = number
  default     = 10000
}
