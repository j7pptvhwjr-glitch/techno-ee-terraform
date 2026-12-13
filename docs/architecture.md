# Techno.ee Infrastructure Architecture

## Overview
This Terraform project provisions a highly available, scalable web application infrastructure on AWS for the Cloud Infrastructure course final project.

## Architecture Diagram

```
                                    ┌─────────────────┐
                                    │   Internet      │
                                    └────────┬────────┘
                                             │
                                    ┌────────▼────────┐
                                    │  Route 53 DNS   │
                                    └────────┬────────┘
                                             │
                                    ┌────────▼────────┐
                                    │  ACM Certificate│
                                    └────────┬────────┘
                                             │
                    ┌────────────────────────┼────────────────────────┐
                    │                        │                        │
            ┌───────▼───────┐        ┌───────▼───────┐        ┌───────▼───────┐
            │  Public Subnet│        │  Public Subnet│        │  Public Subnet│
            │   (eu-west-1a)│        │   (eu-west-1b)│        │   (eu-west-1c)│
            └───────┬───────┘        └───────┬───────┘        └───────┬───────┘
                    │                        │                        │
            ┌───────▼───────┐        ┌───────▼───────┐        ┌───────▼───────┐
            │  NAT Gateway  │        │  NAT Gateway  │        │  NAT Gateway  │
            └───────┬───────┘        └───────┬───────┘        └───────┬───────┘
                    │                        │                        │
                    └────────────────────────┼────────────────────────┘
                                             │
                    ┌────────────────────────┼────────────────────────┐
                    │                        │                        │
            ┌───────▼───────┐        ┌───────▼───────┐        ┌───────▼───────┐
            │ Private Subnet│        │ Private Subnet│        │ Private Subnet│
            │  (eu-west-1a) │        │  (eu-west-1b) │        │  (eu-west-1c) │
            └───────┬───────┘        └───────┬───────┘        └───────┬───────┘
                    │                        │                        │
            ┌───────▼───────┐        ┌───────▼───────┐        ┌───────▼───────┐
            │  App Server   │        │  App Server   │        │  App Server   │
            │  (ASG)        │        │  (ASG)        │        │  (ASG)        │
            └───────┬───────┘        └───────┬───────┘        └───────┬───────┘
                    │                        │                        │
                    └────────────────────────┼────────────────────────┘
                                             │
                    ┌────────────────────────┼────────────────────────┐
                    │                        │                        │
            ┌───────▼───────┐        ┌───────▼───────┐        ┌───────▼───────┐
            │  DB Subnet    │        │  DB Subnet    │        │  DB Subnet    │
            │  (eu-west-1a) │        │  (eu-west-1b) │        │  (eu-west-1c) │
            └───────┬───────┘        └───────┬───────┘        └───────┬───────┘
                    │                        │                        │
            ┌───────▼────────────────────────▼────────────────────────▼───────┐
            │                    RDS PostgreSQL (Multi-AZ)                    │
            └─────────────────────────────────────────────────────────────────┘
```

## Components

### Network Layer
- **VPC**: 10.0.0.0/16 (dev), 10.1.0.0/16 (staging), 10.2.0.0/16 (prod) across 2-3 AZs
- **Public Subnets**: NAT Gateways, ALB, Bastion host
- **Private Subnets**: Application servers (ASG)
- **Database Subnets**: RDS instances (isolated, no internet access)
- **Flow Logs**: VPC traffic monitoring to CloudWatch

### Compute Layer
- **Auto Scaling Group**: t3.micro/small/medium instances per environment
- **Launch Template**: Amazon Linux 2023, Docker, Nginx reverse proxy, CloudWatch Agent
- **Application Load Balancer**: HTTPS termination, health checks, access logs to S3
- **Bastion Host**: SSH access to private instances via SSM/SSH

### Data Layer
- **RDS PostgreSQL 15**: Multi-AZ in prod, encrypted at rest, automated backups
- **S3 Buckets**: Application assets (versioned) and logs (lifecycle policies)

### Security
- **Security Groups**: Least privilege per tier (ALB→App→RDS)
- **IAM Roles**: Instance profiles with SSM, S3 read, CloudWatch permissions
- **Secrets**: Database passwords via Terraform variables (use AWS Secrets Manager in production)
- **Encryption**: EBS, RDS, S3 all encrypted at rest

### Monitoring
- **CloudWatch Dashboards**: EC2, RDS, ALB, ASG metrics
- **Alarms**: CPU, memory, disk, RDS storage/connections, ALB 5xx/latency, ASG capacity
- **SNS**: Email notifications for all alarms

## Deployment

```bash
# Configure environment
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# Initialize and deploy
terraform init
terraform plan
terraform apply
```

## Environment Specifications

| Component | Dev | Staging | Prod |
|-----------|-----|---------|------|
| VPC CIDR | 10.0.0.0/16 | 10.1.0.0/16 | 10.2.0.0/16 |
| AZs | 2 | 3 | 3 |
| Instance Type | t3.micro | t3.small | t3.medium |
| ASG Min/Max/Desired | 1/2/1 | 2/4/2 | 2/6/3 |
| RDS Class | db.t3.micro | db.t3.small | db.t3.medium |
| RDS Storage | 20GB | 50GB | 100GB |
| Backup Retention | 7 days | 14 days | 30 days |
| Deletion Protection | No | No | Yes |
| Multi-AZ | No | No | Yes |

## Estimated Monthly Costs (eu-west-1)

| Component | Dev | Staging | Prod |
|-----------|-----|---------|------|
| EC2 (ASG) | ~$8 | ~$30 | ~$100 |
| RDS | ~$15 | ~$45 | ~$150 |
| NAT Gateways | ~$32 | ~$48 | ~$48 |
| ALB | ~$18 | ~$18 | ~$18 |
| S3 | ~$1 | ~$2 | ~$5 |
| CloudWatch | ~$5 | ~$10 | ~$20 |
| **Total** | **~$79** | **~$153** | **~$341** |

## Security Considerations

1. **Network**: Private subnets for app/db, no direct internet access
2. **Access**: Bastion host for SSH, SSM Session Manager preferred
3. **Encryption**: All data encrypted at rest and in transit (TLS 1.3)
4. **Least Privilege**: IAM roles with minimal required permissions
5. **Monitoring**: VPC Flow Logs, CloudTrail, GuardDuty (recommended)
6. **Secrets**: Use AWS Secrets Manager for production database credentials

## Testing

```bash
# Run validation
./tests/validate.sh

# Run Terratest (requires AWS credentials)
cd tests && go test -v -timeout 30m
```

## CI/CD Pipeline

The GitHub Actions workflow (`.github/workflows/terraform.yml`) provides:
- **Validate**: Format, validate, tfsec, checkov on every PR
- **Plan**: Terraform plan for dev/staging on PR
- **Apply**: Auto-apply to dev on push to develop, staging on push to main
- **Manual**: Prod apply requires manual approval

## Secrets Required for CI/CD

Configure these in GitHub repository settings → Secrets and variables → Actions:

- `AWS_ACCESS_KEY_ID` - AWS access key
- `AWS_SECRET_ACCESS_KEY` - AWS secret key
- `DB_PASSWORD` - Database password
- `SSH_PUBLIC_KEY` - SSH public key for EC2
- `ACM_CERTIFICATE_ARN` - ACM certificate ARN (optional)
- `ALERT_EMAIL` - Email for CloudWatch alerts

## Cleanup

```bash
# Destroy infrastructure
cd environments/dev
terraform destroy
```
