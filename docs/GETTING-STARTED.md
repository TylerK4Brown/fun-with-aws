# Getting Started with AWS and Terraform (SETUP RELATED STUFF ONLY!)
### Prerequisites (skip to step 3 if already done)
1. Install Terraform: ```winget install Hashicorp.Terraform```
2. Install AWS: ```winget install Amazon.AWSCLI```
3. If on a new PC, use ```uv sync``` to sync the dependencies + create the virtual environment.

### If steps 1, 2 and 3 are done
4. Use aws configure to log into AWS - this will be the credentials that Terraform interacts with to provision resources on your behalf.
5. Build your Terraform file based on the services you're going to use. main.tf is an example
   - important to note that you can split terraform files out into multiple different modules if you would like. Terraform does not care about the order or modularity - it'll run the same way regardless.

