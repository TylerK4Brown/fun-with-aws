# An HTTP API Gateway that triggers our lambda 

# Part 1 - creates the API, gives the API an ID.
resource "aws_apigatewayv2_api" "http_api" {
  name          = "simple_http_api"
  protocol_type = "HTTP"
  # CORS config for the API
  # Ensures the preflight OPTIONS request is handled correctly for CORS
  cors_configuration {
    allow_origins = ["*"]
    allow_headers = ["*"]
    allow_methods = ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"]
  }
}

# Part 2 - creates the stage for the API, $default is AWS's built-in name for a root stage - gives you a link with no /dev or /prod prefix
resource "aws_apigatewayv2_stage" "default_stage" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true
}

# Part 3 - points API Gateway at the Lambda via an integration
# AWS_PROXY simply says "forward the entire HTTP request to the Lambda function and return the Lambda's response as-is"
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.http_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.simple_lambda.arn
  payload_format_version = "2.0"
}

# Part 4 - creates the route that connects the API Gateway to the Lambda integration
resource "aws_apigatewayv2_route" "default_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "GET /"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

resource "aws_apigatewayv2_route" "chat" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "POST /chat"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# Part 5 - Allow API Gateway to invoke the Lambda function
resource "aws_lambda_permission" "api_gw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.simple_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}