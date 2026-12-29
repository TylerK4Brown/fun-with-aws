# IAM role so Lambda can run and write logs to CloudWatch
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