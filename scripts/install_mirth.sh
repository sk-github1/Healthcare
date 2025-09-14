#!/bin/bash
set -e
# Basic setup for Amazon Linux 2
yum update -y
amazon-linux-extras install java-openjdk11 -y

# create user
useradd -m -s /bin/bash mirth || true
mkdir -p /opt/mirth
chown mirth:mirth /opt/mirth

# NOTE: Replace below with actual Mirth Connect download URL and license
MIRTH_ZIP_URL="https://s3.amazonaws.com/yourbucket/mirth/mirth-standalone.zip"
cd /tmp
curl -sS -o mirth.zip "$MIRTH_ZIP_URL"
unzip -o mirth.zip -d /opt/mirth
chown -R mirth:mirth /opt/mirth

# Example: create a systemd unit (adapt paths)
cat >/etc/systemd/system/mirth.service <<'EOF'
[Unit]
Description=Mirth Connect
After=network.target

[Service]
User=mirth
Group=mirth
ExecStart=/opt/mirth/mirth-start.sh
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now mirth

# Install CloudWatch logs agent (optional)
yum install -y awslogs
systemctl enable --now awslogsd

# Tag instance
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
aws ec2 create-tags --resources $INSTANCE_ID --tags Key=Name,Value=mirth-connector --region ${AWS_REGION:-ap-south-1}
