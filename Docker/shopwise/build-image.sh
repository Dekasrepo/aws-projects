#!/usr/bin/env bash
set -Eeuo pipefail

# Run this script from its project directory (Docker/shopwise).
IMAGE_NAME="${IMAGE_NAME:-shopwise}"
IMAGE_TAG="${IMAGE_TAG:-dev}"
GITHUB_USERNAME="${GITHUB_USERNAME:-Dekasrepo}"
REPOSITORY_NAME="${REPOSITORY_NAME:-multi-tier-app-code}"
APPLICATION_CODE_FILE_NAME="${APPLICATION_CODE_FILE_NAME:-shopwise}"
AWS_REGION="${AWS_REGION:-eu-west-3}"
SECRET_NAME="${SECRET_NAME:-dev-nest-secrets}"

for command in aws jq docker; do
  command -v "$command" >/dev/null 2>&1 || {
    echo "Required command not found: $command" >&2
    exit 1
  }
done

if [[ -z "$SECRET_NAME" ]]; then
  echo "Set SECRET_NAME to the Secrets Manager secret containing personal_access_token." >&2
  exit 1
fi

echo "Retrieving the GitHub read token from AWS Secrets Manager..."
SECRET_JSON="$(aws secretsmanager get-secret-value \
  --secret-id "$SECRET_NAME" \
  --region "$AWS_REGION" \
  --query SecretString \
  --output text)"
PERSONAL_ACCESS_TOKEN="$(jq -er '.personal_access_token' <<<"$SECRET_JSON")"
unset SECRET_JSON

if [[ -z "$PERSONAL_ACCESS_TOKEN" ]]; then
  echo "The secret does not contain a non-empty personal_access_token." >&2
  exit 1
fi

export DOCKER_BUILDKIT=1
export PERSONAL_ACCESS_TOKEN

echo "Building $IMAGE_NAME:$IMAGE_TAG (database secrets are injected at runtime, not during build)."
docker build \
  --secret id=personal_access_token,env=PERSONAL_ACCESS_TOKEN \
  --build-arg GITHUB_USERNAME="$GITHUB_USERNAME" \
  --build-arg REPOSITORY_NAME="$REPOSITORY_NAME" \
  --build-arg APPLICATION_CODE_FILE_NAME="$APPLICATION_CODE_FILE_NAME" \
  --tag "$IMAGE_NAME:$IMAGE_TAG" \
  .

unset PERSONAL_ACCESS_TOKEN
echo "Built $IMAGE_NAME:$IMAGE_TAG successfully."
