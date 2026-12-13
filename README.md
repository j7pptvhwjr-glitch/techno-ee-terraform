# Techno.ee - Terraform Infrastructure Project

[![Terraform](https://img.shields.io/badge/Terraform-1.7.5+-623CE4?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-Provider-5.0+-FF9900?logo=amazon-aws)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![CI/CD](https://github.com/j7pptvhwjr-glitch/techno-ee-terraform/actions/workflows/terraform.yml/badge.svg)](https://github.com/j7pptvhwjr-glitch/techno-ee-terraform/actions/workflows/terraform.yml)

Final project for Cloud Infrastructure course. Provisions a production-ready AWS infrastructure using Terraform with modular architecture, multiple environments, and CI/CD.

## 🏗️ Architecture

![Architecture Diagram](docs/architecture.md)

**Highlights:**
- **Multi-AZ VPC** with public, private, and database subnets
- **Auto Scaling Group** with Launch Template (Amazon Linux 2023)
- **Application Load Balancer** with HTTPS termination
- **RDS PostgreSQL 15** with encryption, backups, monitoring
- **S3** for assets and logs with versioning/lifecycle
- **CloudWatch** dashboards, alarms, SNS notifications
- **Bastion host** for secure SSH access
- **VPC Flow Logs** for network monitoring

## 📁 Project Structure

```
techno-ee-terraform/
├── .github/workflows/       # CI/CD pipelines
├── docs/                    # Documentation
├── environments/            # Environment-specific configs
│   ├── dev/                 # Development (minimal resources)
│   ├── staging/             # Staging (near-prod)
│   └── prod/                # Production (HA, multi-AZ)
├── modules/                 # Reusable Terraform modules
│   ├── network/             # VPC, subnets, routing, NAT
│   ├── security/            # SGs, IAM, flow logs, key pairs
│   ├── compute/             # ASG, ALB, launch template, bastion
│   ├── storage/             # RDS, S3 buckets
│   └── monitoring/          # CloudWatch dashboards, alarms, SNS
├── tests/                   # Validation & integration tests
├── versions.tf              # Provider versions & backend
├── variables.tf             # Root variables
├── outputs.tf               # Root outputs
└── main.tf                  # Root module composition
```

## 🚀 Quick Start

### Prerequisites
- Terraform >= 1.5.0 (`brew install terraform` / `choco install terraform`)
- AWS CLI configured (`aws configure`)
- SSH key pair (`ssh-keygen -t ed25519`)

### Deploy Development Environment

```bash
# 1. Clone repository
git clone https://github.com/j7pptvhwjr-glitch/techno-ee-terraform.git
cd techno-ee-terraform

# 2. Configure dev environment
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values:
# - db_password
# - ssh_public_key (your public SSH key)
# - acm_certificate_arn (optional, for HTTPS)
# - alert_email (for CloudWatch alarms)

# 3. Initialize Terraform
terraform init

# 4. Review plan
terraform plan

# 5. Apply infrastructure
terraform apply
```

### Deploy Other Environments

```bash
# Staging
cd environments/staging
cp terraform.tfvars.example terraform.tfvars
# Edit values, then:
terraform init && terraform plan && terraform apply

# Production
cd environments/prod
cp terraform.tfvars.example terraform.tfvars
# Edit values, then:
terraform init && terraform plan && terraform apply
```

## 🔧 Configuration

### Required Variables (per environment)

| Variable | Description | Example |
|----------|-------------|---------|
| `db_password` | Database master password | `SecurePass123!` |
| `ssh_public_key` | Your SSH public key | `ssh-ed25519 AAAA... user@host` |
| `alert_email` | Email for CloudWatch alerts | `student@university.edu` |

### Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `acm_certificate_arn` | ACM cert for HTTPS | None (HTTP only) |
| `allowed_ssh_cidr` | CIDR for SSH access | `10.0.0.0/8` |
| `db_username` | Database username | `admin` |

### GitHub Actions Secrets

Configure in GitHub repo Settings → Secrets and variables → Actions:

| Secret | Description |
|--------|-------------|
| `AWS_ACCESS_KEY_ID` | AWS access key |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key |
| `DB_PASSWORD` | Database password |
| `SSH_PUBLIC_KEY` | SSH public key |
| `ACM_CERTIFICATE_ARN` | ACM certificate ARN |
| `ALERT_EMAIL` | Alert email address |

## 🧪 Testing

```bash
# Run validation (format, validate, tfsec, checkov)
./tests/validate.sh

# Run Terratest (requires AWS credentials)
cd tests && go test -v -timeout 30m
```

## 📦 CI/CD Pipeline

The GitHub Actions workflow (`.github/workflows/terraform.yml`):

- **On PR**: Validate → Plan (dev, staging)
- **Push to develop**: Auto-apply to dev
- **Push to main**: Auto-apply to staging
- **Production**: Manual approval required

## 💰 Cost Estimation (eu-west-1, monthly)

| Environment | Est. Cost | Details |
|-------------|-----------|---------|
| Dev | ~$79 | t3.micro, db.t3.micro, 2 NAT GWs |
| Staging | ~$153 | t3.small, db.t3.small, 3 NAT GWs |
| Prod | ~$341 | t3.medium, db.t3.medium Multi-AZ, 3 NAT GWs |

> **Note**: NAT Gateways are the largest cost (~$32/month each). For dev, consider using a single NAT Gateway or NAT Instance to reduce costs.

## 🔐 Security

- All data encrypted at rest (EBS, RDS, S3) and in transit (TLS 1.3)
- Least-privilege Security Groups (ALB→App→RDS)
- IAM roles with minimal permissions (SSM, S3 read, CloudWatch)
- VPC Flow Logs enabled
- No hardcoded secrets (use Terraform variables / AWS Secrets Manager)

## 📚 Documentation

- [Architecture](docs/architecture.md) - Detailed architecture diagram and specifications

## 🎓 Course Requirements Met

✅ Modular Terraform architecture  
✅ Multiple environments (dev, staging, prod)  
✅ Remote state backend (S3 + DynamoDB)  
✅ Variables, outputs, locals  
✅ Security groups, IAM roles  
✅ Auto Scaling + Load Balancing  
✅ RDS with backups, monitoring  
✅ S3 with versioning, lifecycle  
✅ CloudWatch dashboards & alarms  
✅ CI/CD with GitHub Actions  
✅ Validation & testing scripts  
✅ Documentation  

## 📝 License

MIT License - see [LICENSE](LICENSE) for details.

---

**Submitted for**: Cloud Infrastructure Final Project  
**Deadline**: 15.01.2026 23:59:59  
**Repository**: https://github.com/j7pptvhwjr-glitch/techno-ee-terraform
