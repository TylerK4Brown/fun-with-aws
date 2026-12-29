# Provide the API Gateway URL as an output
output "api_url" {
  value = aws_apigatewayv2_stage.default_stage.invoke_url
}

# EC2 instance public IP output
output "ec2_public_ip" {
  value = "http://${aws_instance.fastapi.public_ip}:8000"
}