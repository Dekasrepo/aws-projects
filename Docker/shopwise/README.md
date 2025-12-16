## Production-Ready Laravel E-Commerce on AWS (Docker • ECS • RDS)

### ShopWise is a production-grade, containerized Laravel e-commerce application deployed on AWS using Docker, Amazon ECS (Fargate), and RDS MySQL.

This project demonstrates how a real engineering team would take an existing AWS infrastructure and layer container orchestration, scalability, security, and cost awareness on top of it — not just how to “get an app running.”

------
### ⚠️ Project Context (Read This First)

This project is Part 2 of a multi-stage AWS production deployment series.

It builds directly on the infrastructure created in:

Deploying a Production-Ready E-Commerce Application on AWS: A Complete Guide

The prerequisite project provisions the foundational layer, including:
- VPC with public and private subnets (multi-AZ)
- Route tables, Internet Gateway, and NAT Gateways
- Security groups and IAM roles
- EC2 Instance Connect Endpoint (EICE)

👉 This repository assumes that infrastructure already exists.
The focus here is containerization, orchestration, and operations, not base networking.

-------

### 🏗️ Architecture Overview

**High-Level Architecture**

```
  End Users
                      │
               Amazon Route 53
                      │
        Application Load Balancer (HTTPS)
                      │
        ECS Fargate (Laravel Application)
               Auto Scaling Enabled
                      │
          RDS MySQL (Multi-AZ, Private)
`````
  High-level system overview showing traffic flow and core components.
  
-------

### 📖 Design & Implementation Walkthrough

This project is fully documented in a detailed Medium article covering:
- architecture decisions and trade-offs
- security boundaries and networking choices
- cost considerations and optimizations
- deployment challenges and lessons learned

👉 **Deploying a Production-Ready Laravel E-Commerce App on AWS with Docker, ECS, and RDS**  
https://janeobikwelu.medium.com/deploying-a-production-ready-laravel-e-commerce-app-on-aws-with-docker-ecs-and-rds-f62d57c72d8c

-------

## Detailed Architecture

<img width="476" height="690" alt="Screenshot 2025-12-15 at 08 52 23" src="https://github.com/user-attachments/assets/3437ebdf-14b4-4782-b0b4-0af322a010a4" />


**Three-Tier AWS Architecture**

**Public Layer**

- Application Load Balancer (HTTP → HTTPS)
- NAT Gateways for outbound access
  
**Application Layer (Private Subnets)**

- Dockerized Laravel app running on ECS Fargate
- Auto-scaling based on CPU utilization
- No public IPs

**Data Layer (Private Subnets)**
- RDS MySQL (Multi-AZ)
- Temporary migration server for Flyway
All networking and IAM components are reused from the prerequisite project, mirroring how real teams evolve systems incrementally.


--------


### 🚀 What This Project Demonstrates
- Dockerizing a Laravel application using BuildKit secrets
- Running serverless containers on Amazon ECS Fargate
- Deploying behind an Application Load Balancer with HTTPS
- Managing relational data with RDS MySQL (Multi-AZ)
- Performing automated database migrations with Flyway
- Implementing auto-scaling, logging, and monitoring
- Making cost-aware architectural decisions (NAT, Fargate sizing, Spot)
  
⏱️ Deployment time: ~1–2 hours
💰 Estimated cost: ~$145/month (optimized to ~$70–90 for dev)
📊 Difficulty: Intermediate

--------

### 🧭 How to Use This README

- New here? → Start with Architecture Overview
- Following the Medium article? → Jump to Deployment Flow
- Debugging issues? → See Troubleshooting
- Cost concerns? → Go to Cost Optimization

-------

### ✨ Key Features

**Application**
- Full e-commerce workflow (products, cart, checkout)
- Authentication and authorization
- Admin dashboard

**Platform / Infrastructure**
- Serverless container orchestration with ECS Fargate
- Secure secrets handling with AWS Secrets Manager
- Private subnets and least-privilege security groups
- CloudWatch logging, metrics, and alarms
- Explicit cost optimization strategies

--------

### 🧰 Technology Stack

**Application**
- Laravel 10.x (PHP 8.1+)
- MySQL 8.0
- Apache HTTP Server

**AWS Services**
- ECS (Fargate)
- RDS MySQL
- Application Load Balancer
- ECR
- Secrets Manager
- CloudWatch
- Route 53
- ACM

**DevOps**
- Docker & BuildKit
- Flyway (database migrations)
- Bash automation scripts
- AWS CLI

-------

### 📦 Prerequisites**
- AWS account with required IAM permissions
- AWS CLI v2+
- Docker v20+
- Domain name with ACM SSL certificate
- Completed prerequisite infrastructure project

-------

### 🚀 Deployment Flow (High Level)
- Create secrets in AWS Secrets Manager
- Build Docker image locally using BuildKit
- Push image to Amazon ECR
- Configure ALB, target groups, and HTTPS
- Create ECS cluster, task definition, and service
- Run database migrations
- Validate health checks and auto-scaling

👉 Full step-by-step instructions are documented in the accompanying Medium article.

--------

### 🔒 Security Highlights
- No public IPs on application or database layers
- Secrets never stored in code, images, or environment variables
- IAM roles with least privilege
- HTTPS enforced via ALB + ACM
- ECS Exec and EICE used instead of bastion hosts

-------

### 📊 Monitoring & Operations
- CloudWatch metrics for ECS, ALB, RDS, and NAT Gateways
- Centralized logging with CloudWatch Logs
- Health checks and self-healing via ECS services
- Alarms for CPU, error rates, and unhealthy targets

-------

### 💰 Cost Optimization (Real-World Focus)
Included strategies:
- Fargate Spot for non-production workloads
- NAT Gateway consolidation for dev/staging
- ECS task right-sizing based on metrics
- Log retention tuning
- Scheduled shutdowns for non-prod environments
This project explicitly documents why each cost exists and how to reduce it safely.

-------
### 🐛 Troubleshooting

Common scenarios covered:
- ECS tasks failing health checks
- RDS connectivity issues
- Docker BuildKit secret failures
- Unexpected NAT Gateway costs
- ALB 502 errors
Each issue includes diagnosis steps and fixes, not just symptoms.

-------

### 👤 Author

**Jane Obikwelu**  
Cloud Engineer | Aspiring Solutions Architect

- Medium: https://janeobikwelu.medium.com  
- GitHub: https://github.com/Dekasrepo  

📖 **Design & Deployment Walkthrough:**  
Deploying a Production-Ready Laravel E-Commerce App on AWS with Docker, ECS, and RDS  
https://janeobikwelu.medium.com/deploying-a-production-ready-laravel-e-commerce-app-on-aws-with-docker-ecs-and-rds-f62d57c72d8c 

