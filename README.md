# Fun with AWS
A cute pet project that's helping me learn some AWS cloud fundamentals and how to properly use Terraform on my own!

All of this is in preparation for the ```AWS Certified Solutions Architect - Associate``` certification, which will then help me prepare for the ```AWS Certified Developer - Associate``` exam further down the line. The main goal of this project is to take the process slow, soak in as much as I can about AWS and its many services, and have fun appreciating the small gains every day that I invest time on this project.

### Current progress:
- Terraform state file is stored using an S3 remote backend ([iac/main.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/main.tf), ```terraform init -migrate-state```) so that the state of deployments via Terraform syncs between PCs/teammates

- Lambda function deployed to AWS using Terraform ([iac/lambda.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/lambda.tf), roles/permissions for the Lambda defined in [iac/roles.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/roles.tf)), and can be invoked via an endpoint created using API Gateway ([iac/apigateway.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/apigateway.tf), with roles/perms defined in [iac/roles.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/roles.tf)).

- EC2 FastAPI server deployed out to AWS using Terraform ([iac/ec2.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/ec2.tf), [userdata.sh](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/userdata.sh) for the script that runs when the EC2 instance starts up/reboots, roles and roles/perms defined in [iac/roles.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/roles.tf)) - built to learn the differences between an API running on a long-lasting server vs. a serverless backend using Lambda.

- Very simple frontend that calls upon the endpoints on EC2 and Lambda. Will eventually be expanded upon as more API methods are added (app is titled "API Sanctuary").

- Frontend is hosted on a private S3 bucket sitting behind a CloudFront distribution, ensuring that only CloudFront can access the bucket directly ([iac/frontend.tf](https://github.com/TylerK4Brown/fun-with-aws/blob/main/iac/frontend.tf)). CloudFront also deals with caching the static assets and routing EC2 API requests appropriately 
   - EC2 FastAPI is on HTTP, and browsers block HTTPS -> plain HTTP requests. CloudFront handles the HTTPS part and forwards requests to the EC2 instance over HTTP.
<img width="1264" height="982" alt="image" src="https://github.com/user-attachments/assets/2f2b945a-f9ef-4026-88bb-c97ea338ea41" />
