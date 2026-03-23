output "api_gateway_url" {
  description = "URL of the API Gateway"
  value       = module.api.api_gateway_url
}

output "api_key_value" {
  description = "API key for authentication (keep secret!)"
  value       = module.api.api_key_value
  sensitive   = true
}

output "urls_table_name" {
  description = "Name of the URLs DynamoDB table"
  value       = module.database.urls_table_name
}

output "analytics_table_name" {
  description = "Name of the Analytics DynamoDB table"
  value       = module.database.analytics_table_name
}

output "dashboard_url" {
  description = "CloudWatch Dashboard URL"
  value       = "https://console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${module.monitoring.dashboard_name}"
}
