# ShopWise — Laravel Container Build

ShopWise is a Laravel e-commerce application packaged as a Docker image for a separate Amazon ECS deployment workflow.

This directory contains the Dockerfile and scripts to retrieve the application archive from the private `multi-tier-app-code` repository, build the container image, and push it to Amazon ECR.

> **Scope:** this repository folder handles container build and image publishing. It does not provision the VPC, ECS service, load balancer, RDS, DNS or certificates. The architecture described here is a target deployment design, not evidence of a currently running production system.

## Container build flow

```mermaid
flowchart TD
    A[Private multi-tier-app-code repository] -->|Git and Git LFS| B[BuildKit]
    C[Secrets Manager: Git read token] -->|Build secret mount| B
    B --> D[ShopWise image]
    D --> E[Amazon ECR]
    E --> F[ECS Fargate task]
    G[Secrets Manager: runtime app and DB secrets] --> F
    F --> H[(Amazon RDS MySQL)]
    I[Application Load Balancer] --> F
```

## Prerequisites

- Docker with BuildKit support.
- AWS CLI v2 and an authenticated AWS identity.
- `jq`.
- Read access to the `dev-nest-secrets` secret (or the secret configured through `SECRET_NAME`).
- The secret JSON must contain a non-empty `personal_access_token`.
- The private source repository must contain `shopwise.zip` tracked with Git LFS.

## Build

Run from this directory:

```bash
AWS_REGION=eu-west-3 \
SECRET_NAME=dev-nest-secrets \
IMAGE_TAG=dev \
bash ./build-image.sh
```

Optional environment variables:

- `IMAGE_TAG`: local image tag (defaults to `dev`).
- `GITHUB_USERNAME`: source repository owner (defaults to `Dekasrepo`).
- `REPOSITORY_NAME`: source repository (defaults to `multi-tier-app-code`).
- `APPLICATION_CODE_FILE_NAME`: archive name without `.zip` (defaults to `shopwise`).
- `AWS_REGION`: Secrets Manager region (defaults to `eu-west-3`).
- `SECRET_NAME`: Secrets Manager secret holding the Git read token.

The database password is not read by the build script and is not embedded in the image.

## Push to ECR

Create the ECR repository before running this command. The script intentionally fails if the repository does not exist.

```bash
IMAGE_TAG=dev AWS_REGION=eu-west-3 bash ./push-image.sh
```

The script derives the AWS account ID from the active AWS CLI identity unless `AWS_ACCOUNT_ID` is explicitly set. It pushes the local image; it does not deploy ECS resources.

## Runtime configuration

Provide Laravel configuration through the ECS task definition. Use environment variables for non-sensitive values and Secrets Manager references for sensitive values.

At minimum, review and provide:

- `APP_ENV`, `APP_DEBUG`, `APP_KEY`, `APP_URL`.
- `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`.
- `DB_PASSWORD` through a Secrets Manager reference.

The image removes the source archive's `.env` file so credentials cannot be carried into the image from the archive. Confirm the application's required environment variables before deploying.

## Security decisions

- Build token is mounted through Docker BuildKit, not passed as a build argument.
- Git clone uses a temporary HTTP authorization header; Git metadata is removed in the same build layer.
- Database secrets are injected at runtime, not during image build.
- Application container exposes port 80 only.
- The ECR push script does not automatically create repositories or other AWS resources.

## Limitations and validation

This is not a claim of production readiness. Before production use, validate the Docker build, Laravel startup, ECS task definition, IAM secret access, database connectivity, health checks, TLS termination, logging, image scanning and rollback procedure.

No Docker build, ECR push or AWS deployment was executed as part of the portfolio update.
