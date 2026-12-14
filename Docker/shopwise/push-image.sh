#!/usr/bin/env bash
set -Eeuo pipefail

ECR_REPO_NAME="${ECR_REPO_NAME:-shopwise}"
LOCAL_IMAGE_NAME="${LOCAL_IMAGE_NAME:-shopwise}"
IMAGE_TAG="${IMAGE_TAG:-dev}"
AWS_REGION="${AWS_REGION:-eu-west-3}"
AWS_ACCOUNT_ID="${AWS_ACCOUNT_ID:-$(aws sts get-caller-identity --query Account --output text)}"

for command in aws docker; do
  command -v "$command" >/dev/null 2>&1 || {
    echo "Required command not found: $command" >&2
    exit 1
  }
done

if [[ ! "$AWS_ACCOUNT_ID" =~ ^[0-9]{12}$ ]]; then
  echo "AWS_ACCOUNT_ID must be a 12-digit AWS account ID." >&2
  exit 1
fi

REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
IMAGE_URI="${REGISTRY}/${ECR_REPO_NAME}:${IMAGE_TAG}"

if ! aws ecr describe-repositories --repository-names "$ECR_REPO_NAME" --region "$AWS_REGION" >/dev/null 2>&1; then
  echo "ECR repository '$ECR_REPO_NAME' was not found. Create it deliberately before pushing." >&2
  exit 1
fi

docker image inspect "${LOCAL_IMAGE_NAME}:${IMAGE_TAG}" >/dev/null
aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker tag "${LOCAL_IMAGE_NAME}:${IMAGE_TAG}" "$IMAGE_URI"
docker push "$IMAGE_URI"

echo "Pushed $IMAGE_URI"
