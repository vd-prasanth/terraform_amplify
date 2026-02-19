output "frontend_url" {
  description = "Amplify frontend URL"
  value       = "https://${var.production_branch}.${aws_amplify_app.frontend.default_domain}"
}

output "api_url" {
  description = "Backend API URL (Lambda Function URL)"
  value       = aws_lambda_function_url.backend.function_url
}

output "amplify_app_id" {
  description = "Amplify app ID"
  value       = aws_amplify_app.frontend.id
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = aws_lambda_function.backend.function_name
}
