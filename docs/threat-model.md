# Threat Model — Linux II Challenge Environment

## What are we protecting? Assets, in order of value

| Priority | Asset | Description | Impact if Compromised |
|----------|-------|-------------|----------------------|
| 1 | Database (db-01) | PostgreSQL with application data, credentials | Data theft, corruption, ransomware, regulatory fines |
| 2 | TLS Private Keys (app-01) | Web server certificate private key | MITM attacks, impersonation, session hijacking |
| 3 | Admin SSH Keys | Access to all four nodes | Full infrastructure compromise |
| 4 | Log Data (logs-01) | Centralized audit trail | Loss of forensic evidence, compliance violation |
| 5 | Configuration State | Terraform state, Ansible configs | Infrastructure manipulation, persistence |
| 6 | Backup Files | Database dumps on db-01 | Data loss, potential credential exposure |

## From whom? Adversaries with different capabilities and motives

| Adversary | Capabilities | Motives | Relevant Assets |
|-----------|--------------|---------|-----------------|
| **External Internet Attacker** | Network scanning, exploit public services, brute force, credential stuffing | Opportunistic compromise, cryptomining, ransomware, botnet recruitment | Web service (app), SSH (bastion) |
| **Compromised Bastion Insider** | Legitimate SSH access to bastion, lateral movement tools | Escalate to app/db/logs, data exfiltration | All internal nodes |
| **Malicious Operator** | Valid sudo access per operator policy, Ansible control | Abuse privileges, plant backdoors, modify configs | All nodes via Ansible/SSH |
| **Supply Chain Attacker** | Compromised base images, malicious packages | Persistent access, supply chain propagation | All nodes via package updates |

## What can go wrong? Data flow walkthrough

### Flow 1: Grader accesses bastion via SSH
- **Attacker position:** Internet, knows bastion public IP
- **Threats:** SSH brute force, key compromise, vulnerability in SSH daemon
- **Mitigations:** mgmt_cidr restriction, key-only auth, fail2ban, hardened sshd_config

### Flow 2: Grader accesses web service via HTTPS
- **Attacker position:** Internet, targets app-01 public IP
- **Threats:** TLS downgrade, certificate spoofing, web app exploits, DoS
- **Mitigations:** TLS 1.2/1.3 only, HSTS, secure ciphers, nginx sandboxing, rate limiting

### Flow 3: Admin manages app/db/logs via bastion ProxyJump
- **Attacker position:** Compromised bastion or stolen bastion key
- **Threats:** Lateral movement, privilege escalation, credential theft
- **Mitigations:** nftables restrict SSH to bastion IP only, separate keys per node, auditd logging

### Flow 4: App connects to database
- **Attacker position:** Compromised app-01
- **Threats:** SQL injection, data exfiltration, database takeover
- **Mitigations:** nftables allow only app IP to db port, least-privilege DB user, no internet egress from db

### Flow 5: All nodes ship logs to logs-01
- **Attacker position:** Compromised node, network sniffing
- **Threats:** Log injection, log tampering, log exfiltration, DoS log collector
- **Mitigations:** rsyslog over TCP with queue, separate log files per host, logrotate, no internet egress from logs

### Flow 6: Database backup to local filesystem
- **Attacker position:** Compromised db-01
- **Threats:** Backup theft, backup corruption, ransomware encryption
- **Mitigations:** Backup stored off-node (on logs-01 via rsync in production), retention policy, restore tested

### Flow 7: Terraform/Ansible state management
- **Attacker position:** Compromised CI/CD or developer machine
- **Threats:** State manipulation, secret injection, resource hijacking
- **Mitigations:** Remote state with encryption + locking, no secrets in repo, CI secret store

## What are we doing about it, and what are we not?

| Control | Threats Addressed | Gaps / Not Addressed |
|---------|-------------------|---------------------|
| mgmt_cidr SSH restriction | External SSH brute force, scanning | Does not protect against compromised mgmt IP |
| Key-only SSH auth | Password spraying, credential stuffing | Private key theft not mitigated |
| fail2ban on SSH | Automated brute force | Distributed/low-and-slow attacks |
| nftables default-deny | Lateral movement, unauthorized access | Host compromise bypasses network controls |
| IPv6 neighbor discovery allowed | IPv6 connectivity | NDP spoofing not mitigated |
| SELinux Enforcing (Rocky) | Container escape, privilege escalation | Kernel exploits, SELinux policy bypass |
| AppArmor Enforcing (Ubuntu) | Application compromise | Profile bypass, kernel exploits |
| auditd on shadow/sudoers/sudo | Credential changes, privilege abuse | Does not prevent, only detects |
| AIDE integrity checking | Binary modification, rootkits | Requires manual/periodic check, not real-time |
| systemd sandbox (webapp) | Web app exploitation | Not full container isolation |
| TLS 1.2/1.3 only | Downgrade attacks, weak ciphers | Certificate validation relies on CA trust |
| Database no internet egress | Data exfiltration, C2 | Does not prevent exfiltration via app |
| Backup off-node (design) | Ransomware, data loss | Not implemented in exam (local only) |
| Remote state + locking | State corruption, concurrent runs | S3/DynamoDB compromise not addressed |

### Explicit non-goals (threats we decided not to address)

| Threat | Reason |
|--------|--------|
| **DDoS protection** | Out of scope for exam; AWS Shield Free provides basic protection |
| **WAF / application layer attacks** | Web app is minimal static content; no user input |
| **Encrypted backups** | Adds complexity; backup stored on separate node in production design |
| **Certificate transparency / ACME** | Self-signed CA sufficient for exam; production would use Let's Encrypt |
| **HSM / hardware key storage** | Cost and complexity disproportionate to exam scope |
| **Real-time log alerting / SIEM** | Centralized collection implemented; alerting is operational maturity |
| **Network intrusion detection (Suricata/Zeek)** | Complexity; nftables logging + auditd provides baseline |
| **Immutable infrastructure (no SSH at all)** | Exam requires SSH access for defence demonstration |
| **Zero-trust network (mTLS everywhere)** | Overhead for 4-node exam environment; TLS on web service only |
| **Supply chain verification (SLSA, sigstore)** | Base images from official AWS marketplace; out of scope |
| **Physical security / cloud provider insider** | Trust AWS Free Tier; not in threat model |
