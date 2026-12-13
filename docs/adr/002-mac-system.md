# ADR-002: Mandatory Access Control System Selection

## Status
Accepted

## Context
The hardening baseline (FR-27) requires:
- SELinux Enforcing on RHEL-family nodes (Rocky Linux 9)
- AppArmor Enforcing on Debian-family nodes (Ubuntu 24.04)
- Disabling either is an automatic deduction

The choice is effectively mandated by OS family, but we must justify the dual approach and document configuration.

## Options Considered

### 1. SELinux on all nodes (force RHEL family)
**Pros:**
- Single MAC system to learn/manage
- Stronger policy language (type enforcement)
- Better multi-level security (MLS) support
- Industry standard for RHEL/Fedora

**Cons:**
- Requires all nodes to be Rocky/RHEL
- Violates "at least one node must run each family" requirement
- Ubuntu SELinux support is experimental/poor
- Steep learning curve for policy writing

### 2. AppArmor on all nodes (force Debian family)
**Pros:**
- Single MAC system
- Simpler profile syntax (path-based)
- Native to Ubuntu
- Easier to write custom profiles

**Cons:**
- Requires all nodes to be Ubuntu
- Violates "at least one node must run each family" requirement
- Rocky Linux AppArmor support requires extra packages
- Weaker confinement than SELinux type enforcement

### 3. Native MAC per OS family (SELinux on Rocky, AppArmor on Ubuntu)
**Pros:**
- Satisfies "at least one node each family" requirement
- Uses each OS's native, best-supported MAC
- No fighting upstream defaults
- Demonstrates breadth of knowledge

**Cons:**
- Two different policy languages to learn
- Different tooling (semanage vs aa-*)
- Different troubleshooting approaches
- Audit rules differ slightly

### 4. Disable MAC entirely
**Pros:**
- Simpler configuration
- No policy debugging

**Cons:**
- **Automatic deduction per FR-27**
- Fails hardening baseline
- Unacceptable for exam

## Decision
**Native MAC per OS family:** SELinux Enforcing on Rocky Linux 9 nodes (app-01, logs-01), AppArmor Enforcing on Ubuntu 24.04 nodes (bastion-01, db-01).

## Consequences
**Easy:**
- Meets FR-27 exactly as written
- Each OS runs its battle-tested default
- Ansible roles can be OS-family specific

**Hard:**
- Must maintain two sets of MAC verification tasks
- SELinux boolean management vs AppArmor profile management
- Different audit log formats
- Troubleshooting requires OS-specific knowledge

**Would revisit if:**
- Single OS family mandated by updated requirements
- Custom policy development needed (would standardize on SELinux)
