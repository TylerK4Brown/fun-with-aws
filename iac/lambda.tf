# Lambda function resource definition

resource "aws_lambda_function" "simple_lambda" {
  function_name = "simple_lambda"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "handler.lambda_handler"
  timeout       = 30
  runtime       = "python3.12"
  filename      = "${path.module}/../lambda.zip"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}