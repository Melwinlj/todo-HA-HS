#!/bin/bash
# =============================================================
# Tasky — Full deploy script
# Usage: ./deploy.sh <aws-account-id> <region> <db-password>
# =============================================================
set -euo pipefail

AWS_ACCOUNT_ID=${1:?"AWS account ID required"}
AWS_REGION=${2:-"us-east-1"}
DB_PASSWORD=${3:?"DB password required"}
PROJECT="tasky"
FRONTEND_IMAGE="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${PROJECT}-frontend:latest"
BACKEND_IMAGE="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${PROJECT}-backend:latest"

echo "==> Logging in to ECR..."
aws ecr get-login-password --region "${AWS_REGION}" \
  | docker login --username AWS --password-stdin \
    "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

echo "==> Building & pushing backend..."
docker build -t "${BACKEND_IMAGE}" ./backend
docker push "${BACKEND_IMAGE}"

echo "==> Building & pushing frontend..."
docker build -t "${FRONTEND_IMAGE}" ./frontend
docker push "${FRONTEND_IMAGE}"

echo "==> Applying Terraform..."
cd terraform
terraform init -input=false
terraform apply -auto-approve \
  -var="aws_region=${AWS_REGION}" \
  -var="db_password=${DB_PASSWORD}"

echo "==> Done! ALB DNS:"
terraform output alb_dns
