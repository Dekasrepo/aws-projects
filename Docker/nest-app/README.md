# Nest — Laravel Container Build

This directory packages the Nest Laravel application into a Docker image and provides a separate script to push that image to Amazon ECR.

The application archive is retrieved from the private `nest-app-code` repository. The archive is expected to be named `nest.zip` and tracked with Git LFS.

> This project documents the container build and image publishing layer. It does not provision or validate the AWS networking, RDS, ECS, load balancer, DNS or certificate infrastructure.

## Build flow

```mermaid
flowchart TD
    A[Private nest-app-code repository] -->|Git and Git LFS| B[BuildKit]
    C[Secrets Manager: Git read token] -->|Build secret mount| B
    B --> D[Nest Docker image]
    D --> E[Amazon ECR]
    E --> F[ECS task]
    G[Secrets Manager: runtime app and DB secrets] --> F
    F --> H[(Amazon RDS MySQL)]
    I[Application Load Balancer] --> F
```

## Prerequisites

- Docker with BuildKit support.
- AWS CLI v2 authenticated to the intended account.
- `jq`.
- Permission to read the configured Secrets Manager secret.
- Secret JSON with a non-empty `personal_access_token` field.
- Read access to the private `nest-app-code` repository and its Git LFS objects.

## Build

Run from this directory:

```bash
AWS_REGION=eu-west-3 \
SECRET_NAME=dev-nest-secrets \
IMAGE_TAG=dev \
bash ./build-image.sh
```

Override the defaults with `IMAGE_TAG`, `GITHUB_USERNAME`, `REPOSITORY_NAME`, `APPLICATION_CODE_FILE_NAME`, `AWS_REGION` and `SECRET_NAME`.

## Push to ECR

Create the ECR repository first. The script fails if it does not exist; it does not create AWS resources.

```bash
IMAGE_TAG=dev AWS_REGION=eu-west-3 bash ./push-image.sh
```

The account ID is derived from the active AWS CLI identity unless `AWS_ACCOUNT_ID` is supplied. This command pushes an existing local image; it does not deploy an ECS task or service.

## Runtime configuration

The Docker image does not contain an application `.env` file or database password. Configure the ECS task definition with the Laravel settings required by the application:

- `APP_ENV`, `APP_DEBUG`, `APP_KEY`, `APP_URL`.
- `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`.
- `DB_PASSWORD` through a Secrets Manager reference.

Grant the ECS task execution role only the permissions needed to retrieve the relevant secret. Verify the actual Laravel configuration before deploying.

## Security decisions

- Git token is mounted with BuildKit and is not supplied as a Docker build argument.
- Git metadata is removed in the same image layer as the clone.
- Database credentials are runtime configuration, not image build inputs.
- The image exposes port 80 only.
- The ECR push script does not create infrastructure.

## Validation status

The build, container startup, image scan, ECR push and ECS deployment have not been executed as part of this documentation and hardening pass. No AWS resources have been created or changed.
