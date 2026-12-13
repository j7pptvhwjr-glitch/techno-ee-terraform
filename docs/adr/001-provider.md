# ADR-001: Cloud Provider Selection

## Status
Accepted

## Context
The Linux II Challenge requires deploying a four-node Linux environment on a cloud provider. The provider must support:
- Free tier or low-cost hosting for exam duration
- IPv6 (ULA fd30:30::/48) on VPC
- Fixed private IP assignment
- Terraform provider maturity
- Security groups at provider level
- S3 + DynamoDB for Terraform remote backend

## Options Considered

### 1. AWS Free Tier
**Pros:**
- 750 hours/month t2.micro/t3.micro (12 months free)
- Mature Terraform provider (hashicorp/aws)
- Full IPv6 support on VPC
- S3 + DynamoDB native for backend
- Comprehensive security groups
- Extensive documentation and community
- eu-west-1 region available

**Cons:**
- Free tier expires after 12 months
- IPv6 requires explicit VPC association
- NAT Gateway costs (~$0.045/hr each) if used
- Complex IAM for least-privilege

**Cost:** ~$0/month (within free tier limits for 4x t3.micro)

### 2. Oracle Cloud Always Free
**Pros:**
- 4 Ampere ARM cores + 24GB RAM always free
- 2 AMD VMs always free
- 10 TB/month network egress free
- No expiration
- Native IPv6 support

**Cons:**
- ARM architecture (compatibility concerns for x86 images)
- Less mature Terraform provider
- Limited region selection
- Complex networking (VCN vs VPC concepts)
- No native S3/DynamoDB equivalent for backend

**Cost:** $0/month (always free)

### 3. Hetzner Cloud
**Pros:**
- Very low cost (~€3.29/month for CX22)
- Excellent Terraform provider
- Simple networking
- Good performance

**Cons:**
- No free tier (pay from day 1)
- No native IPv6 ULA on private networks
- No native object store/DynamoDB for backend
- Single region (Germany) - latency for grader unknown

**Cost:** ~€13/month for 4x CX22

### 4. Proxmox / WSL
**Pros:**
- Full control, no cloud costs
- Can run locally

**Cons:**
- Not a cloud provider (violates "cloud provider" requirement)
- Grader cannot access from their account
- No Terraform provider for Proxmox (community only)
- Networking complexity for dual-stack
- No S3/DynamoDB equivalent

**Cost:** Hardware/electricity only

## Decision
**AWS Free Tier (eu-west-1)** — t3.micro instances, VPC with IPv6, S3+DynamoDB backend.

## Consequences
**Easy:**
- Terraform provider is gold standard
- All required services native
- Grader likely has AWS experience
- Free tier covers exam duration

**Hard:**
- Must create backend resources manually first
- NAT Gateway costs if used (avoided by using IGW + security groups)
- Free tier limits require monitoring
- IPv6 on VPC requires explicit CIDR association

**Would revisit if:**
- Free tier expires during extended exam period
- Grader requires different region
- ARM architecture required (Oracle)
