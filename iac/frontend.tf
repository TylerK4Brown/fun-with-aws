# Frontend infrastructure for the API Sanctuary project
# Frontend will be hosted on a private S3 bucket with CloudFront as the CDN
# CloudFront will then have two origins it knows about - 
# --- one for the S3 bucket to host the website, 
# --- and one for the EC2 instance so that HTTP requests to the APIs can be routed correctly.

# 1. Private S3 bucket for the Vite static build
resource "aws_s3_bucket" "frontend" {
  bucket_prefix = "api-sanctuary-frontend-"
  force_destroy = true # let's Terraform destroy the bucket even if it contains objects
}

# Block public access to the S3 bucket to ensure it remains private
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 2. CloudFront Origin Access Control (let only CloudFront read from the bucket)
resource "aws_cloudfront_origin_access_control" "frontend" {
  name = "api-sanctuary-frontend-oac"
  description = "Allow CloudFront to access the private S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior = "always"
  signing_protocol = "sigv4"
}

# AWS-managed CloudFront policies (avoid cryptic UUID generated IDs and have the data blocks look up names by their human-readable name)
# Part 1: cache static S3 files at the edge using the optimized caching policy
data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

# Part 2: never cache a live EC2 /health or /agent API response
data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}

# Part 3: forward browser headers/query strings to EC2 cleanly
data "aws_cloudfront_origin_request_policy" "all_viewer_except_host" {
  name = "Managed-AllViewerExceptHostHeader"
}

# 3. CloudFront distribution (Origin 1 = S3 fronend, Origin 2 = EC2 FastAPI instance)
resource "aws_cloudfront_distribution" "sanctuary" {
    enabled = true
    default_root_object = "index.html"

    # Origin #1: Private S3 bucket for the frontend
    origin {
      domain_name = aws_s3_bucket.frontend.bucket_regional_domain_name
      origin_id   = "s3-frontend"
      origin_access_control_id = aws_cloudfront_origin_access_control.frontend.id
    }

    # Origin #2: EC2 FastAPI instance
    origin {
      domain_name = aws_instance.fastapi.public_dns
      origin_id   = "ec2-fastapi"

      custom_origin_config {
        http_port              = 8000
        https_port             = 443
        origin_protocol_policy = "http-only"
        origin_ssl_protocols = ["TLSv1.2"]
      }
    }

    # Default behavior to serve static React files from S3
    default_cache_behavior {
      target_origin_id = "s3-frontend"
      viewer_protocol_policy = "redirect-to-https"
      allowed_methods = ["GET", "HEAD"]
      cached_methods  = ["GET", "HEAD"]
      cache_policy_id = data.aws_cloudfront_cache_policy.caching_optimized.id
    }

    # Proxy /health and /agent API requests to the EC2 FastAPI instance
    ordered_cache_behavior {
      path_pattern = "/health"
      target_origin_id = "ec2-fastapi"
      viewer_protocol_policy = "redirect-to-https"
      allowed_methods = ["GET", "HEAD", "OPTIONS"]
      cached_methods  = ["GET", "HEAD"]
      cache_policy_id = data.aws_cloudfront_cache_policy.caching_disabled.id
      origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer_except_host.id
    }

    ordered_cache_behavior {
      path_pattern = "/agent"
      target_origin_id = "ec2-fastapi"
      viewer_protocol_policy = "redirect-to-https"
      allowed_methods = ["GET", "HEAD", "OPTIONS", "POST", "PUT", "DELETE", "PATCH"]
      cached_methods  = ["GET", "HEAD"]
      cache_policy_id = data.aws_cloudfront_cache_policy.caching_disabled.id
      origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer_except_host.id
    }

    restrictions {
      geo_restriction {
        restriction_type = "none"
      }
    }

    viewer_certificate {
      cloudfront_default_certificate = true
    }
}

# 4. S3 Bucket Policy which grants only this specific cloudfront distribution access to the S3 bucket via s3:GetObject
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



