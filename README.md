# Production-Style AWS VPC & EC2 Infrastructure with Terraform

This repository provisions a modular, production-style AWS network and web server architecture using **Terraform (Infrastructure as Code)** with automated **GitHub Actions CI validation**.

## Architecture Overview
- **VPC (`10.0.0.0/16`)** with DNS support and hostnames enabled
- **Multi-AZ Subnets:** Public Subnet (`ap-south-1a`) for web/ALB tier and Private Subnet (`ap-south-1b`) for database/backend tier
- **Networking:** Internet Gateway and Public Route Table associated with the Public Subnet
- **Compute & Automation:** EC2 instance (`t3.micro`) dynamically fetching the latest **Amazon Linux 2023 AMI** via a Terraform `data` source, bootstrapped with **Nginx** using `user_data`
- **Security Best Practices:** Security Group allowing HTTP (80) and restricting SSH (22) to internal VPC CIDR (`10.0.0.0/16`)
- **FinOps Governance:** Standardized resource tagging (`Name`, `Project`, `Environment`, `ManagedBy`) across all AWS resources for cost tracking
- **CI/CD Validation:** Automated GitHub Actions workflow running `terraform init` and `terraform validate` on every push

## File Structure
- `providers.tf` — Terraform and AWS provider version constraints
- `variables.tf` — Reusable input variables (region, CIDR blocks, instance type, project tags)
- `vpc.tf` — VPC, Public/Private Subnets, Internet Gateway, and Route Tables
- `ec2.tf` — Dynamic AMI lookup, Security Group, and Nginx EC2 instance
- `outputs.tf` — Exposes created VPC ID, Subnet IDs, and EC2 Public IP
- `.github/workflows/terraform-validate.yml` — GitHub Actions CI pipeline

## Usage
```bash
terraform init
terraform plan
terraform apply
