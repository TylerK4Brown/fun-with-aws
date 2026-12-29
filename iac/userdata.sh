#!/bin/bash

# A quick install script for setting up FastAPI on an EC2 instance
# dnf is Linux's package manager on Amazon Linux 2023
# flag -y answers yes to all prompts
dnf install -y python3 python3-pip
pip3 install fastapi uvicorn
# app_code comes from the Terraform templatefile variable passed to this script, which points at ec2/ec2_api.py
cat <<'PY' > /home/ec2-user/app.py
${app_code}
PY
# nohup runs the command in the background and ignores hangup signals - prevents linux from killing the process when the terminal closes
nohup uvicorn app:app --app-dir /home/ec2-user --host 0.0.0.0 --port 8000 &