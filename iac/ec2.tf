# EC2 instance definition

resource "aws_instance" "fastapi" {
  ami           = data.aws_ami.al2023.id
  instance_type = "t3.micro"
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  vpc_security_group_ids = [aws_security_group.fastapi_sg.id]
  # Update - add the subnet for the EC2 instance to be placed in the private subnet
  subnet_id = aws_subnet.private_a.id

# Primary EBS (Elastic Block Store) volume for the EC2 instance
# user_data_replace_on_change ensures that the EC2 instance will be replaced if the user_data ever changes (this defaults to false - user_data is run once on instance creation)
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  user_data = templatefile("${path.module}/userdata.sh", {
    app_code = file("${path.module}/../ec2/ec2_api.py")
  })
  user_data_replace_on_change = true
}

# Security group for the EC2 instance
resource "aws_security_group" "fastapi_sg" {
  name        = "fastapi_sg"
  description = "Allows traffic into the FastAPI EC2 instance on port 8000, allows all outbound traffic"
  vpc_id      = aws_vpc.main.id

# ingress = incoming traffic rules
# egress = outgoing traffic rules
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    # Allow inbound traffic from only within the VPC 
    cidr_blocks = [aws_vpc.main.cidr_block]
  }

# From and to port being 0 means all ports are allowed for outgoing traffic
# protocol -1 means all protocols are allowed for outgoing traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}