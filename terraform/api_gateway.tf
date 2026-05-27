# --- REST API ---

resource "aws_api_gateway_rest_api" "simple_service" {
  name = var.service_name

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# --- /upload resource and POST method ---

resource "aws_api_gateway_resource" "upload" {
  rest_api_id = aws_api_gateway_rest_api.simple_service.id
  parent_id   = aws_api_gateway_rest_api.simple_service.root_resource_id
  path_part   = "upload"
}

resource "aws_api_gateway_method" "upload_post" {
  rest_api_id      = aws_api_gateway_rest_api.simple_service.id
  resource_id      = aws_api_gateway_resource.upload.id
  http_method      = "POST"
  authorization    = "NONE"
  api_key_required = true
}

resource "aws_api_gateway_integration" "upload_lambda" {
  rest_api_id             = aws_api_gateway_rest_api.simple_service.id
  resource_id             = aws_api_gateway_resource.upload.id
  http_method             = aws_api_gateway_method.upload_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.simple_service.invoke_arn
}

# --- Allow API Gateway to invoke the Lambda ---

resource "aws_lambda_permission" "apigw_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.simple_service.function_name
  principal     = "apigateway.amazonaws.com"
  # Scope to this API only (any stage, any method)
  source_arn = "${aws_api_gateway_rest_api.simple_service.execution_arn}/*/*"
}

# --- Deployment and stage ---

resource "aws_api_gateway_deployment" "simple_service" {
  rest_api_id = aws_api_gateway_rest_api.simple_service.id

  # Redeploy whenever the API shape changes
  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.upload.id,
      aws_api_gateway_method.upload_post.id,
      aws_api_gateway_integration.upload_lambda.id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "v1" {
  rest_api_id   = aws_api_gateway_rest_api.simple_service.id
  deployment_id = aws_api_gateway_deployment.simple_service.id
  stage_name    = "v1"

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# --- API key and usage plan ---

resource "aws_api_gateway_api_key" "simple_service" {
  name = "${var.service_name}-key"
}

resource "aws_api_gateway_usage_plan" "simple_service" {
  name = "${var.service_name}-plan"

  api_stages {
    api_id = aws_api_gateway_rest_api.simple_service.id
    stage  = aws_api_gateway_stage.v1.stage_name
  }
}

resource "aws_api_gateway_usage_plan_key" "simple_service" {
  key_id        = aws_api_gateway_api_key.simple_service.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.simple_service.id
}
