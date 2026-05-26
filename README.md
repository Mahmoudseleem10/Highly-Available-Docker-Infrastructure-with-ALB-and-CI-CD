# Automated Highly-Available AWS Infrastructure with Docker & GitHub Actions

An enterprise-grade Infrastructure as Code (IaC) project using **Terraform** to deploy a highly available, secure, and load-balanced web application running on **Docker** containers within AWS. The entire workflow is fully automated using a **GitHub Actions CI/CD Pipeline**.

## Architecture Overview

The infrastructure is designed with security and high availability best practices:
- **Application Load Balancer (ALB):** Acts as the public entry point, distributing incoming HTTP traffic across multiple EC2 instances.
- **EC2 Instances (Web Servers):** Two identical Ubuntu servers running an Nginx web application inside Docker containers.
- **Security Groups (Firewalls):** - The ALB is open to public HTTP traffic (Port 80).
  - The EC2 instances **only** accept HTTP traffic coming from the ALB's Security Group, completely isolating them from direct internet attacks. SSH (Port 22) is restricted for secure management.
- **Remote Backend:** Terraform state is securely stored and locked using an **AWS S3 Bucket** and **DynamoDB** to ensure team collaboration without conflicts.

## Tech Stack
- **Cloud Provider:** AWS (EC2, ALB, Security Groups, S3, DynamoDB)
- **Infrastructure as Code:** Terraform
- **Containerization:** Docker (Nginx)
- **CI/CD Automation:** GitHub Actions
- **OS:** Ubuntu Linux

## Repository Structure
```text
├── .github/workflows/
│   └── terraform.yml      # GitHub Actions CI/CD Pipeline
├── main.tf                # Main AWS Infrastructure Resources (EC2, ALB, SG)
├── providers.tf           # Terraform Providers & Remote Backend Configuration
├── variables.tf           # Reusable configuration variables
└── README.md              # Project Documentation
