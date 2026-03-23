output "create_url_function_name" {
  description = "Name of the create URL Lambda function"
  value       = aws_lambda_function.create_url.function_name
}

output "create_url_function_arn" {
  description = "ARN of the create URL Lambda function"
  value       = aws_lambda_function.create_url.arn
}

output "create_url_invoke_arn" {
  description = "Invoke ARN of the create URL Lambda function"
  value       = aws_lambda_function.create_url.invoke_arn
}

output "redirect_function_name" {
  description = "Name of the redirect Lambda function"
  value       = aws_lambda_function.redirect.function_name
}

output "redirect_function_arn" {
  description = "ARN of the redirect Lambda function"
  value       = aws_lambda_function.redirect.arn
}

output "redirect_invoke_arn" {
  description = "Invoke ARN of the redirect Lambda function"
  value       = aws_lambda_function.redirect.invoke_arn
}

output "get_analytics_function_name" {
  description = "Name of the get analytics Lambda function"
  value       = aws_lambda_function.get_analytics.function_name
}

output "get_analytics_function_arn" {
  description = "ARN of the get analytics Lambda function"
  value       = aws_lambda_function.get_analytics.arn
}

output "get_analytics_invoke_arn" {
  description = "Invoke ARN of the get analytics Lambda function"
  value       = aws_lambda_function.get_analytics.invoke_arn
}

output "delete_url_function_name" {
  description = "Name of the delete URL Lambda function"
  value       = aws_lambda_function.delete_url.function_name
}

output "delete_url_function_arn" {
  description = "ARN of the delete URL Lambda function"
  value       = aws_lambda_function.delete_url.arn
}

output "delete_url_invoke_arn" {
  description = "Invoke ARN of the delete URL Lambda function"
  value       = aws_lambda_function.delete_url.invoke_arn
}
