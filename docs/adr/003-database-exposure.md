# ADR-003: Database Exposure Model

## Status
Accepted

## Context
The database node (db-01) must run PostgreSQL and be accessible only from the application node (app-01). Requirements:
- FR-17: db accepts SSH only from bastion, PostgreSQL only from app
- FR-17: db has no route to the internet — outbound connections fail
- Must support IPv6 connectivity between nodes

## Options Considered

### 1. Private subnet + NAT Gateway for db egress (standard 3-tier)
**Pros:**
- Standard AWS architecture pattern
- db can reach internet for updates via NAT
- Clear separation of tiers

**Cons:**
- Violates FR-17: "db has no route to the internet — outbound connections fail"
- NAT Gateway costs ~$32/month each (need 2 for HA)
- Adds complexity

### 2. Private subnet, NO NAT Gateway, security group egress deny
**Pros:**
- Meets FR-17 exactly: no internet route
- Zero NAT Gateway cost
- Simpler architecture
- Security group + nftables defense in depth

**Cons:**
- db cannot reach package repos for updates
- Cannot use AWS services (S3, CloudWatch) directly
- Requires local package mirror or proxy for updates

### 3. Private subnet, VPC endpoints for AWS services only
**Pros:**
- Allows S3/CloudWatch/SSM access without internet
- Still no general internet access
- Meets "no internet route" requirement

**Cons:**
- VPC endpoints have cost (~$7.30/month each)
- Complex to configure per-service
- Still needs package mirror for OS updates

### 4. Same subnet as app, nftables enforce no internet
**Pros:**
- Simplest network topology
- nftables output chain enforces no internet
- Security groups provide defense in depth

**Cons:**
- Less network segmentation
- Single subnet = larger blast radius if SG misconfigured

## Decision
**Option 2: Single private subnet, NO NAT Gateway, nftables output chain default-drop on db-01.**

Provider-level security group on db has NO egress rules to 0.0.0.0/0. nftables on db-01 has output chain policy drop with only explicit allows to logs-01 (rsyslog) and DNS (for potential repo access).

## Consequences
**Easy:**
- Zero NAT Gateway cost (~$64/month saved)
- Meets FR-17 exactly
- Simple to verify: `curl` from db-01 times out

**Hard:**
- OS updates require local mirror or manual intervention
- No CloudWatch agent direct metric push (use SSM or logs-01 relay)
- AIDE database updates manual
- Package installs during Ansible run need packages pre-cached or local repo

**Would revisit if:**
- Automated patching without internet becomes hard requirement
- Compliance requires VPC endpoints for audit trails
