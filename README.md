# AWS Application Containerization Projects

This repository contains the container build and Amazon ECR publishing workflows for two PHP/Laravel applications:

- **Nest** — source archive is retrieved from the private `nest-app-code` repository.
- **ShopWise** — source archive is retrieved from the private `multi-tier-app-code` repository.

The focus here is the application-container layer: retrieving source code, building images with Docker BuildKit, and publishing images to Amazon ECR. The repository does **not** provision the VPC, RDS database, ECS cluster, load balancer, DNS or certificates.

> **Project status:** hands-on learning and portfolio project. The scripts and architecture need environment-specific validation before production use. No claim is made that the current AWS environment is deployed or running.

## Architecture at a glance

```mermaid
flowchart TD
    A[Private application source repository] -->|Git + Git LFS| B[Docker BuildKit]
    C[AWS Secrets Manager] -->|Short-lived build step mount: Git read token| B
    B --> D[Application image]
    D -->|Explicit push script| E[Amazon ECR]
    E --> F[Amazon ECS task definition]
    G[AWS Secrets Manager] -->|Runtime secret references| F
    F --> H[Laravel application container]
    H --> I[(Amazon RDS MySQL)]
    J[Application Load Balancer] --> H
    K[Route 53 and ACM] --> J
```

The diagram describes the intended deployment flow. This repository contains the image build and ECR push scripts; ECS, ALB, RDS, Route 53 and ACM configuration is managed separately.

## Repository layout

```text
.
├── Docker/
│   ├── nest-app/
│   │   ├── Dockerfile
│   │   ├── build-image.sh
│   │   ├── push-image.sh
│   │   ├── start-services.sh
│   │   └── AppServiceProvider.php
│   └── shopwise/
│       ├── Dockerfile
│       ├── build-image.sh
│       ├── push-image.sh
│       ├── start-services.sh
│       ├── AppServiceProvider.php
│       └── README.md
└── README.md
```

## Build prerequisites

- Docker with BuildKit support.
- AWS CLI v2 authenticated to the intended AWS account.
- `jq`.
- Permission to read the relevant Secrets Manager secret.
- A GitHub token with read access to the relevant private source repository.
- The source repository must contain the named ZIP archive tracked with Git LFS.

The build secret JSON must contain a non-empty `personal_access_token` property. The token is mounted as a BuildKit secret during the clone step; the Dockerfile removes Git metadata in that same build layer and does not write the token into the image.

## Build an image

Run each script from its own directory.

### Nest

```bash
cd Docker/nest-app
AWS_REGION=eu-west-3 SECRET_NAME=dev-nest-secrets IMAGE_TAG=dev bash ./build-image.sh
```

### ShopWise

```bash
cd Docker/shopwise
AWS_REGION=eu-west-3 SECRET_NAME=dev-nest-secrets IMAGE_TAG=dev ./build-image.sh
```

The build scripts use these defaults, which can be overridden through environment variables:

| Variable | Purpose |
|---|---|
| `IMAGE_TAG` | Local image tag; defaults to `dev` |
| `GITHUB_USERNAME` | Source repository owner |
| `REPOSITORY_NAME` | Private source repository |
| `APPLICATION_CODE_FILE_NAME` | ZIP archive name without extension |
| `AWS_REGION` | Region containing the build-token secret |
| `SECRET_NAME` | Secrets Manager secret containing `personal_access_token` |

The database password is deliberately **not** retrieved or supplied during image build.

## Push to Amazon ECR

Create the ECR repository deliberately before running the push script. The script fails if the repository does not exist; it does not create AWS resources.

Example:

```bash
cd Docker/nest-app
IMAGE_TAG=dev AWS_REGION=eu-west-3 bash ./push-image.sh
```

For ShopWise, run the same command from `Docker/shopwise`.

The script derives the AWS account ID from the active AWS CLI identity unless `AWS_ACCOUNT_ID` is supplied explicitly. It tags and pushes the already-built local image. It does not deploy an ECS service.

## Runtime configuration and secrets

The image intentionally does not contain an application `.env` file or database password. Configure the ECS task definition with environment variables for non-secret settings and Secrets Manager references for sensitive values.

At minimum, validate the application's required Laravel settings and supply the appropriate values for:

- `APP_ENV` and `APP_DEBUG` (use `production` and `false` for a production environment).
- `APP_KEY` and `APP_URL`.
- `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`.
- `DB_PASSWORD` through an ECS Secrets Manager reference, never as a Docker build argument or image layer.

Use an ECS task execution role that can retrieve only the required secrets. Do not place credentials in source files, shell history, Docker build arguments or image environment variables.

## Operational and security notes

- The build token is retrieved from Secrets Manager and passed to BuildKit as a secret mount.
- The image clone step uses a temporary Git HTTP authorization header rather than embedding the token in the clone URL.
- Git metadata is removed in the same image layer as the clone.
- Database credentials are supplied at runtime, not baked into the image.
- The image exposes HTTP port 80 only; the database port is not exposed by the application container.
- The ECR push script requires the target repository to exist before it runs.
- Use immutable, identifiable image tags for release workflows rather than relying on `latest`.
- Review IAM permissions, source repository access, container scanning, image retention, ECS health checks, logging and deployment rollback before production use.

## Validation status

The repository changes are documentation and configuration improvements. Docker builds, image scans, ECR pushes and ECS deployments have not been run as part of this update. No AWS resources have been created or changed.

## Author

Jane Obikwelu
