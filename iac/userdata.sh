#!/bin/bash

# A quick install script for setting up FastAPI on an EC2 instance
# dnf is Linux's package manager on Amazon Linux 2023
# flag -y answers yes to all prompts
dnf install -y python3 python3-pip
pip3 install fastapi uvicorn boto3
# app_code comes from the Terraform templatefile variable passed to this script, which points at ec2/ec2_api.py
cat <<'PY' > /home/ec2-user/app.py
${app_code}
PY

# Create a systemd service for FastAPI to run it as a background service
# Linux's built-in service manager will now manage the FastAPI service
# previous approach did not ensure the service would restart automatically

# network.target = wait until the VM's network card is up before starting FastAPI
# multi-user.target = auto-start service on every normal server boot
cat <<'SERVICE' >> /etc/systemd/system/fastapi.service
[Unit]
Description=FastAPI Service
After=network.target

[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user
ExecStart=/usr/bin/python3 -m uvicorn app:app --host 0.0.0.0 --port 8000
Restart=always
RestartSec=3s

[Install]
WantedBy=multi-user.target
SERVICE

# Reload systemd to recognize the new service and start it (enable starts it on every future boot, --now means start it immediately)
systemctl daemon-reload
systemctl enable --now fastapi.service