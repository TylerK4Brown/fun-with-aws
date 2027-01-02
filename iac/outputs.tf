# Provide the API Gateway URL as an output
output "api_url" {
  value = aws_apigatewayv2_stage.default_stage.invoke_url
}

# EC2 instance public IP output
output "ec2_private_ip" {
  value = "http://${aws_instance.fastapi.private_ip}:8000"
}

output "ec2_instance_id" {
  value = aws_instance.fastapi.id
}

#
output "frontend_bucket" {
  value = aws_s3_bucket.frontend.id
}

output "sanctuary_url" {
  value = "https://${aws_cloudfront_distribution.sanctuary.domain_name}"
}