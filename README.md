# CloudForm — Modular Terraform Three-Tier Stack with Remote State

A modular, production-structured **Three-Tier AWS Infrastructure** provisioned with **Terraform** (`>= 1.10.0`), featuring **S3 Remote State with native locking**, **environment-isolated workspaces (`dev` / `prod`)**, and **zero hardcoded networking IDs**.

![alt text](docs/assets/cloudform.png)

---

## Architecture Overview

```mermaid
flowchart TD
    User["Public Internet User"] -->|"HTTP :80"| IGW["Internet Gateway"]
    IGW --> ALB["Tier 1: Application Load Balancer<br/>(Public Subnets • 2 AZs)"]
    ALB -->|"HTTP :80 (ALB SG)"| ASG["Tier 2: Auto Scaling Group<br/>(Private App Subnets • Amazon Linux 2023)"]
    ASG -->|"PostgreSQL :5432 (App SG)"| RDS["Tier 3: Amazon RDS PostgreSQL 15<br/>(Private DB Subnets • Encrypted)"]
    ASG -.->|"Outbound Updates"| NAT["NAT Gateway (Public Subnet)"]
    TF["Terraform CLI"] <-->|"Remote State & Lockfile"| S3["Amazon S3 Backend"]
```

---

## Repository Structure

```
cloudform/
├── terraform.tf              # Terraform >= 1.10.0, AWS provider, S3 remote state backend
├── main.tf                   # Root module wiring (VPC, ALB, Compute, Database) & data sources
├── variables.tf              # Typed input variables
├── outputs.tf                # Outputs (alb_dns_name, asg_name, db_endpoint, vpc_id, workspace)
├── terraform.tfvars.dev      # Development environment values (t3.micro, db.t3.micro, Single-AZ)
├── terraform.tfvars.prod     # Production environment values (t3.small, db.t3.small, Multi-AZ)
└── modules/
    ├── vpc/                  # Custom VPC, Public/Private App/Private DB subnets, IGW, NAT GW, Route Tables
    ├── alb/                  # Application Load Balancer, Target Group, HTTP Listener, ALB Security Group
    ├── compute/              # Launch Template, Auto Scaling Group, App Security Group
    └── database/             # RDS PostgreSQL 15, DB Subnet Group, DB Security Group
```

---

## Environment Comparison (`dev` vs. `prod`) 

| Parameter | Development (`dev`) | Production (`prod`) |
|---|---|---|
| **App Instance Type** | `t3.micro` | `t3.small` |
| **ASG Capacity** | `min: 1`, `desired: 1`, `max: 2` | `min: 2`, `desired: 2`, `max: 4` |
| **CloudWatch Monitoring** | Basic | Detailed |
| **RDS Instance Class** | `db.t3.micro` (20 GB) | `db.t3.small` (50 GB) |
| **RDS Multi-AZ** | `false` | `true` |

---

## Deployment & Verification Guide

### 1. Create Remote State Bucket & Initialize
```bash
aws s3api create-bucket --bucket cloudstore-terraform-remote-state --region ap-south-1 --create-bucket-configuration LocationConstraint=ap-south-1
terraform init
```

### 2. Select Workspace & Validate
```bash
terraform workspace new dev
terraform validate
```

### 3. Plan & Apply (`dev`)
```bash
terraform plan -var-file="terraform.tfvars.dev" -var="db_password=YourStrongPassword123!"
terraform apply -var-file="terraform.tfvars.dev" -var="db_password=YourStrongPassword123!"
```

### 4. Verify
Open the `alb_dns_name` output URL in your browser to view the live **CloudForm** Three-Tier Stack status page.

### 5. Clean Up
```bash
terraform destroy -var-file="terraform.tfvars.dev" -var="db_password=YourStrongPassword123!"
aws s3 rb s3://cloudstore-terraform-remote-state --force
```
