#!/bin/bash
set -euo pipefail

# Usage: ./deploy.sh [image_tag]
# Deploys the payment backend service.

IMAGE_TAG="${1:-${IMAGE_TAG:-latest}}"
APP_DIR="/home/ubuntu/payment"

cd "$APP_DIR"

# Login to ECR
aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"

echo "=== Deploying payment-backend (${IMAGE_TAG}) ==="
IMAGE_TAG="$IMAGE_TAG" docker compose -f docker-compose.prod.yml pull backend
docker rm -f payment-backend-1 2>/dev/null || true
IMAGE_TAG="$IMAGE_TAG" docker compose -f docker-compose.prod.yml up -d --force-recreate

# Run migrations
docker compose -f docker-compose.prod.yml exec -T backend alembic upgrade head

# Cleanup old images
docker image prune -f

echo "=== Deploy complete ==="
docker compose -f docker-compose.prod.yml ps
