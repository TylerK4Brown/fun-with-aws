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

# IAM role for EC2
# Instance profiles are automatically created when you attach an IAM role to an EC2 instance
# They still need to be defined in Terraform as aws_iam_instance_profile resources
resource "aws_iam_role" "ec2_exec" {
  name = "ec2_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# Create a similar policy for the EC2 role to allow invoking Bedrock models
resource "aws_iam_role_policy" "ec2_bedrock" {
  role = aws_iam_role.ec2_exec.id
  name = "ec2_bedrock_invoke"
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

# Instance profile for the EC2 role
# Soon we will attach a Bedrock permission to the EC2 role
# and soon we will attach this instance profile to the actual EC2 instance, which will allow it to assume the EC2 role and use the attached permissions.
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2_instance_profile"
  role = aws_iam_role.ec2_exec.name
}

# Bonus for SAA-CO3 - this lets you open a terminal session on the EC2 instance straight from the AWS console without SSH keys or opening port 22
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_exec.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# S3 Bucket Policy which grants only this specific cloudfront distribution access to the S3 bucket via s3:GetObject
resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
        # Source ARN from the API request must match the CloudFront distribution
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.sanctuary.arn
          }
        }
      }
    ]
  })
}
