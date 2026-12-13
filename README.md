# Linux II Challenge — Reproducible Hardened Environment

**Provider:** AWS Free Tier (documented in ADR-001)  
**Status:** Exam submission  
**Last verified:** 2026-12-14

---

## What this environment is and what it runs

A four-node Linux infrastructure deployed entirely from code on AWS Free Tier:
- **bastion-01** (Ubuntu 24.04) — SSH entry point, only node with public SSH access
- **app-01** (Rocky Linux 9) — HTTPS web service with TLS 1.2/1.3, nginx reverse proxy
- **db-01** (Ubuntu 24.04) — PostgreSQL database, no internet access
- **logs-01** (Rocky Linux 9) — Centralized log collector (rsyslog)

All nodes on a private dual-stack network (IPv4: 10.30.0.0/16, IPv6 ULA: fd30:30::/48) with hand-written nftables firewalls, SELinux/AppArmor enforced, auditd monitoring, AIDE integrity checking, and automated backups.

---

## Prerequisites

| Tool | Version |
|------|---------|
| Terraform | ≥ 1.7.0 |
| Ansible | ≥ 2.15 (core) |
| AWS CLI | ≥ 2.0 |
| SSH client | OpenSSH ≥ 8.0 |
| jq | ≥ 1.6 |

**AWS Account Requirements:**
- Free Tier eligible (or paid account)
- Permissions: EC2, VPC, IAM, S3, DynamoDB
- Region: eu-west-1 (default, changeable via `aws_region` variable)

**Backend Resources (create once before first run):**
```bash
# S3 bucket for Terraform state (with encryption + versioning)
aws s3api create-bucket --bucket linux-ii-terraform-state --region eu-west-1 \
  --create-bucket-configuration LocationConstraint=eu-west-1
aws s3api put-bucket-versioning --bucket linux-ii-terraform-state \
  --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket linux-ii-terraform-state \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-public-access-block --bucket linux-ii-terraform-state \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

# DynamoDB table for state locking
aws dynamodb create-table --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST --region eu-west-1
```

---

## Build Instructions

**1. Clone and enter terraform directory:**
```bash
git clone <your-repo-url>
cd linux-ii-challenge/terraform
```

**2. Configure variables:**
```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values:
# - mgmt_cidr: YOUR_PUBLIC_IP/32 (e.g., 203.0.113.42/32)
# - ssh_public_key: contents of ~/.ssh/id_ed25519.pub
```

**3. Initialize and apply Terraform:**
```bash
terraform init
terraform plan
terraform apply
# Wait ~3-5 minutes for all four nodes to provision
```

**4. Run Ansible playbook:**
```bash
cd ../ansible
ansible-playbook -i inventory.sh site.yml
# Wait ~5-10 minutes for full hardening baseline
```

**5. Verify deployment:**
```bash
# Check all nodes reachable
ansible all -i inventory.sh -m ping

# Verify web service
curl -k https://$(terraform -chdir=../terraform output -raw app_public_ip)/health
# Should return: healthy
```

---

## How to Connect to Each Node

**Bastion (direct from your machine):**
```bash
ssh sysadmin@$(terraform -chdir=terraform output -raw bastion_public_ip)
```

**App, DB, Logs (via bastion ProxyJump):**
```bash
# Add to ~/.ssh/config for convenience:
Host bastion
    HostName <bastion-public-ip>
    User sysadmin
    IdentityFile ~/.ssh/id_ed25519

Host app-01 db-01 logs-01
    User sysadmin
    IdentityFile ~/.ssh/id_ed25519
    ProxyJump bastion
```

Then:
```bash
ssh app-01      # or db-01, logs-01
```

---

## How to Verify It Works

| Check | Command | Expected Result |
|-------|---------|-----------------|
| All nodes pingable | `ansible all -i inventory.sh -m ping` | All green |
| SSH hardening | `ssh -o PreferredAuthentications=password sysadmin@<bastion-ip>` | Permission denied |
| HTTPS service | `curl -k https://<app-ip>/health` | `healthy` |
| TLS version | `testssl.sh <app-ip>` | TLS 1.2/1.3 only |
| SELinux (db) | `ssh db-01 getenforce` | `Enforcing` |
| AppArmor (app) | `ssh app-01 aa-status` | `enforce` mode |
| nftables loaded | `ssh <node> nft list ruleset` | Rules present, policy drop |
| Logs arriving | `ssh logs-01 ls /var/log/remote/*/` | Four directories with logs |
| Auditd rules | `ssh <node> auditctl -l` | shadow, sudoers, sudo rules |
| AIDE database | `ssh <node> ls /var/lib/aide/aide.db` | File exists |
| Backup timer | `ssh db-01 systemctl list-timers db-backup.timer` | Active, next run shown |
| systemd sandbox | `ssh app-01 systemd-analyze security webapp.service` | Score < 5.0 |
| IPv6 connectivity | `ssh app-01 ping6 fd30:30::30` | Replies from db-01 |
| db no internet | `ssh db-01 curl -I https://google.com --max-time 5` | Timeout/fail |

---

## How to Destroy

```bash
cd terraform
terraform destroy
# Type 'yes' to confirm
```

This removes all AWS resources. The S3 state bucket and DynamoDB lock table are NOT destroyed (they persist for future runs).

---

## Known Limitations

1. **AMI IDs** are hardcoded for eu-west-1. For other regions, update `node_definitions` in `terraform.tfvars`.
2. **Free Tier limits**: t3.micro instances, 30GB EBS. May hit limits if other resources exist.
3. **IPv6 on AWS**: Requires VPC IPv6 CIDR association. Works in eu-west-1 Free Tier.
4. **TLS certificates** are self-signed by generated CA. For production, use ACM or Let's Encrypt.
5. **Backup encryption**: Database dumps are not encrypted at rest. Add GPG encryption for production.
6. **No monitoring/alerting** beyond local log collection. Add Prometheus/Grafana for production.
7. **Ansible inventory** requires Terraform state to exist. Run `terraform apply` first.

---

## Repository Structure

```
.
├── README.md
├── .gitignore
├── .github/workflows/ci.yml
├── terraform/
│   ├── main.tf, variables.tf, outputs.tf, versions.tf, backend.tf
│   ├── terraform.tfvars.example
│   ├── .terraform.lock.hcl
│   ├── modules/node/{main.tf,variables.tf,outputs.tf}
│   └── templates/{cloud-init.yaml.tftpl,nftables-*.conf.tftpl}
├── ansible/
│   ├── ansible.cfg, inventory.sh, site.yml
│   ├── group_vars/all.yml
│   └── roles/{common,ssh,firewall,audit,hardening,backup,logshipping,webapp}
└── docs/
    ├── threat-model.md
    ├── detection.md
    ├── disaster-recovery.md
    ├── hardening-report.md
    ├── network-diagram.svg
    └── adr/{001-provider.md,002-mac-system.md,003-database-exposure.md,004-secrets-handling.md,005-log-shipping.md}
```
