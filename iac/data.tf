# Grabs the latest Amazon Linux 2023 AMI automatically for an x86_64 architecture

data "aws_ami" "al2023" {
    most_recent = true
    owners      = ["amazon"]
    filter {
        name   = "name"
        values = ["al2023-ami-2023*-x86_64"]
    }
}
