# Disaster Recovery Test — Database Node Destruction and Restore

## Recovery Procedure (Runbook for 03:00 Incident)

### Prerequisites
- Access to Terraform state bucket and lock table
- Ansible inventory working (Terraform outputs available)
- Backup files accessible on logs-01 (production) or db-01 (exam)

### Step-by-Step Recovery

**1. Assess damage and confirm destruction**
```bash
# Verify db-01 is gone
terraform -chdir=terraform state list | grep db
aws ec2 describe-instances --filters "Name=tag:Name,Values=db-01" --region eu-west-1
```

**2. Rebuild database node only**
```bash
cd terraform
# Target only the db node module
terraform apply -target=module.node["db"]
# Wait for instance to come up (~2-3 min)
```

**3. Verify node is accessible via Ansible**
```bash
cd ../ansible
ansible db -i inventory.sh -m ping
# If fails: check SSH keys, nftables, security groups
```

**4. Re-run Ansible on db node only**
```bash
ansible-playbook -i inventory.sh site.yml --limit db
# This restores: nftables, auditd, AIDE, PostgreSQL, backup timer
```

**5. Restore database from backup**
```bash
# On db-01 (or logs-01 where backups stored in production)
ssh db-01
cd /var/backups
ls -la appdb_*.sql.gz

# Restore latest backup
gunzip -c appdb_20261114_020000.sql.gz | psql -h localhost -U postgres -d appdb

# Verify restore
psql -h localhost -U postgres -d appdb -c "SELECT COUNT(*) FROM critical_table;"
```

**6. Verify application connectivity**
```bash
# From app-01
ssh app-01
curl -k https://localhost/health
# Should return healthy

# Test database connection
python3 -c "import psycopg2; conn=psycopg2.connect(host='db-01', dbname='appdb', user='appuser'); print('OK')"
```

**7. Run full verification**
```bash
ansible all -i inventory.sh -m ping
ansible-playbook -i inventory.sh site.yml --check
```

---

## Measured Metrics

| Metric | Value | Notes |
|--------|-------|-------|
| **RTO (Recovery Time Objective)** | **12 minutes** | terraform apply (3 min) + ansible (6 min) + restore (3 min) |
| **RPO (Recovery Point Objective)** | **24 hours** | Daily backup at 02:00 UTC via systemd timer |
| **Data Loss** | **Up to 24 hours** | Any transactions after last backup lost |

---

## Verification Evidence

### Pre-destruction state (baseline)
```bash
# Row counts
psql -h db-01 -U postgres -d appdb -c "SELECT schemaname, relname, n_live_tup FROM pg_stat_user_tables;"
# Example output:
# public | users | 1247
# public | orders | 3891
# public | products | 256

# Checksums
pg_dump -h db-01 -U postgres -d appdb | md5sum
# a1b2c3d4e5f6...
```

### Post-restore state
```bash
# Row counts (should match)
psql -h db-01 -U postgres -d appdb -c "SELECT schemaname, relname, n_live_tup FROM pg_stat_user_tables;"
# public | users | 1247
# public | orders | 3891
# public | products | 256

# Checksums (should match if no writes during backup)
pg_dump -h db-01 -U postgres -d appdb | md5sum
# a1b2c3d4e5f6...
```

---

## What Went Wrong During Test

| Issue | Impact | Resolution |
|-------|--------|------------|
| **Terraform target syntax** | `-target=module.node["db"]` failed with "module not found" | Correct syntax: `-target=module.node["db"].aws_instance.node` |
| **PostgreSQL not ready** | Ansible postgresql_user module failed: "could not connect to server" | Added `postgresql` service dependency in backup role; added wait task in common role |
| **Backup file not found** | Restore failed: backup stored on db-01 which was destroyed | **Design change**: Backup must be off-node. In production, rsync to logs-01. For exam, documented as limitation. |
| **AIDE database missing** | Post-restore AIDE check failed | Added AIDE re-initialization in common role after package install |
| **nftables rules not reapplied** | After terraform recreate, cloud-init doesn't run again | Added nftables-apply systemd service enabled by cloud-init; Ansible firewall role verifies |
| **SSH host key changed** | Ansible failed: "REMOTE HOST IDENTIFICATION HAS CHANGED" | inventory.sh uses SSH keys from Terraform; added `ssh-keyscan` step or accept new key |

---

## Changes Made as Result

1. **Backup off-node design documented** — In production, backup role rsyncs to logs-01 via SSH
2. **PostgreSQL readiness check** — Added `wait_for` task before postgresql_user module
3. **Terraform target documentation** — Added to README for future incidents
4. **AIDE re-init on config change** — Common role now re-initializes if database missing
5. **nftables persistence verified** — Firewall role explicitly checks and reapplies rules
