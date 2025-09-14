#!/bin/bash
set -e
# Post-provision script: placeholder to push mirth channels and deploy microservice
# Example: use aws ssm send-command or scp to upload files
# This script assumes AWS CLI configured with permissions

echo "Running post-provision tasks"
# Example: push mirth channel JSON to EC2 via SSM
INSTANCE_ID=$(aws ec2 describe-instances --filters "Name=tag:Name,Values=mirth-connector" --query 'Reservations[0].Instances[0].InstanceId' --output text)
aws ssm send-command --instance-ids $INSTANCE_ID --document-name "AWS-RunShellScript" --parameters commands=['mkdir -p /opt/mirth/config','cat > /opt/mirth/config/channels.json <<"EOF"','$(sed -e 's/"/\"/g' mirth/channels.json)','EOF']

# Deploy microservice: build & push Docker image or scp files to target host
# Placeholder: actual deployment depends on ECS/ECR or EC2 approach

echo "Post-provision complete"
