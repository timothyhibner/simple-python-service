output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.simple_service.bucket
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.simple_service.arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.simple_service.function_name
}

output "api_endpoint" {
  description = "URL for the POST /upload endpoint"
  value       = "https://${aws_api_gateway_rest_api.simple_service.id}.execute-api.${var.aws_region}.amazonaws.com/${aws_api_gateway_stage.v1.stage_name}/upload"
}

output "api_key" {
  description = "API key value — include as x-api-key header in every request"
  value       = aws_api_gateway_api_key.simple_service.value
  sensitive   = true
}
