# Stores the Terraform state in an S3 bucket
# Makes it so that Terraform state is stored remotely and shared across PCs or team members
terraform {
  backend "s3" {
    bucket = "terraform-state-bucket-tyler"
    key    = "terraform.tfstate"
    region = "us-east-1"
    # prevents multiple Terraform processes from modifying the state at the same time
    use_lockfile = true
  }
}

provider "aws" {
    region = "us-east-1"
}

# 1. Zip Lambda function code automatically so that Lambda can access it
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda"
  output_path = "${path.module}/../lambda.zip"
}

# 2. IAM role so Lambda can run and write logs to CloudWatch
# The first block essentially says "which service is allowed to assume this role" - which is lambda in this case
# The second block essentially says "what can you do while assuming this role" - which in this case is writing logs to CloudWatch and executing the Lambda function
resource "aws_iam_role" "lambda_exec" {
  name = "lambda_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Block #2 - purpose described above
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "bedrock_invoke" {
  role = aws_iam_role.lambda_exec.id
  name = "lambda_bedrock_invoke"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = ["bedrock:InvokeModel"]
        Effect = "Allow"
        Resource = "*"
      }
    ]
  })
}

# 3. Lambda function resource
resource "aws_lambda_function" "simple_lambda" {
  function_name = "simple_lambda"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "handler.lambda_handler"
  timeout       = 30
  runtime       = "python3.12"
  filename      = "${path.module}/../lambda.zip"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}

# 4. An HTTP API Gateway that triggers our lambda 

# Part 1 - creates the API, gives the API an ID.
resource "aws_apigatewayv2_api" "http_api" {
  name          = "simple_http_api"
  protocol_type = "HTTP"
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

#5 - Allow API Gateway to invoke the Lambda function
resource "aws_lambda_permission" "api_gw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.simple_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}

output "api_url" {
  value = aws_apigatewayv2_stage.default_stage.invoke_url
}