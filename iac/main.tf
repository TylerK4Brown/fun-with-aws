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

# Zip Lambda function code automatically so that Lambda can access it
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda"
  output_path = "${path.module}/../lambda.zip"
}