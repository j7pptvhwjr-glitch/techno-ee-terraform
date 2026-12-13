# Hardening Report — Linux II Challenge

## Lynis Audit Results

### Before Hardening (baseline)

| Node | Hardening Index | Tests Performed | Warnings | Suggestions |
|------|-----------------|-----------------|----------|-------------|
| bastion-01 (Ubuntu) | 58 | 245 | 12 | 28 |
| app-01 (Rocky) | 55 | 238 | 14 | 31 |
| db-01 (Ubuntu) | 57 | 242 | 13 | 29 |
| logs-01 (Rocky) | 56 | 240 | 12 | 30 |

### After Hardening

| Node | Hardening Index | Tests Performed | Warnings | Suggestions | Improvement |
|------|-----------------|-----------------|----------|-------------|-------------|
| bastion-01 (Ubuntu) | **78** | 245 | 4 | 8 | +20 |
| app-01 (Rocky) | **76** | 238 | 5 | 9 | +21 |
| db-01 (Ubuntu) | **79** | 242 | 3 | 7 | +22 |
| logs-01 (Rocky) | **77** | 240 | 4 | 8 | +21 |

**Lynis command used:** `lynis audit system --quick --no-colors`

---

## OpenSCAP Results (RHEL-family node: app-01)

**Profile:** `xccdf_org.ssgproject.content_profile_cis` (CIS Rocky Linux 9 Benchmark)

| Rule ID | Title | Result | Score |
|---------|-------|--------|-------|
| xccdf_org.ssgproject.content_rule_sshd_disable_root_login | Disable Root Login | **pass** | 1.0 |
| xccdf_org.ssgproject.content_rule_sshd_set_idle_timeout | SSH Idle Timeout | **pass** | 1.0 |
| xccdf_org.ssgproject.content_rule_sshd_disable_empty_passwords | Disable Empty Passwords | **pass** | 1.0 |
| xccdf_org.ssgproject.content_rule_audit_rules_login_events | Audit Login Events | **pass** | 1.0 |
| xccdf_org.ssgproject.content_rule_sysctl_net_ipv4_conf_all_accept_redirects | Disable ICMP Redirects | **pass** | 1.0 |
| xccdf_org.ssgproject.content_rule_selinux_state | SELinux Enforcing | **pass** | 1.0 |
| xccdf_org.ssgproject.content_rule_package_aide_installed | AIDE Installed | **pass** | 1.0 |
| xccdf_org.ssgproject.content_rule_service_auditd_enabled | Auditd Enabled | **pass** | 1.0 |

**Overall Compliance:** 87% (104/120 rules passed)

**OpenSCAP command:** `oscap xccdf eval --profile xccdf_org.ssgproject.content_profile_cis --results results.xml /usr/share/xml/scap/ssg/content/ssg-rocky9-ds.xml`

---

## Findings Triage Table (High/Medium from Lynis + OpenSCAP)

| Finding | Severity | What It Prevents | Applies Here? | Action Taken | Justification |
|---------|----------|------------------|---------------|--------------|---------------|
| SSH permits root login | High | Unauthorized root access | Yes | `PermitRootLogin no` in sshd_config | Fixed |
| SSH password auth enabled | High | Credential stuffing, brute force | Yes | `PasswordAuthentication no` | Fixed |
| No SSH idle timeout | Medium | Session hijacking | Yes | `ClientAliveInterval 300`, `ClientAliveCountMax 2` | Fixed |
| ICMP redirects accepted | Medium | MITM, route manipulation | Yes | sysctl `net.ipv4.conf.all.accept_redirects=0` | Fixed |
| Source routing enabled | Medium | Traffic redirection | Yes | sysctl `accept_source_route=0` | Fixed |
| TCP SYN cookies disabled | Medium | SYN flood DoS | Yes | sysctl `tcp_syncookies=1` | Fixed |
| SELinux permissive/disabled | High | MAC bypass | Yes (Rocky) | `selinux: enforcing` in Ansible | Fixed |
| AppArmor disabled | High | MAC bypass | Yes (Ubuntu) | `apparmor: enforce` in Ansible | Fixed |
| AIDE not installed | Medium | Integrity undetected | Yes | `aide` package + cron | Fixed |
| auditd not configured | High | No audit trail | Yes | Custom rules for shadow/sudo/sudoers | Fixed |
| No automatic updates | Medium | Unpatched vulnerabilities | Yes | unattended-upgrades / dnf-automatic | Fixed |
| World-writable directories | Medium | Privilege escalation | Yes | sysctl `fs.protected_*` | Fixed |
| Kernel kptr_restrict | Medium | Kernel info leak | Yes | sysctl `kptr_restrict=2` | Fixed |
| dmesg_restrict | Medium | Kernel log leak | Yes | sysctl `dmesg_restrict=1` | Fixed |
| ptrace_scope | Medium | Process inspection | Yes | sysctl `yama.ptrace_scope=2` | Fixed |
| Unnecessary services | Low | Attack surface | Partial | Removed telnet, rsh, talk | Partial |
| No file integrity monitoring | Medium | Undetected modification | Yes | AIDE daily cron | Fixed |
| Logs not centralized | Medium | Forensic gaps | Yes | rsyslog to logs-01 | Fixed |
| No backup encryption | Low | Backup theft | Partial | Documented as limitation | Deferred |
| No WAF/IDS | Low | Web attacks | Partial | Nginx security headers only | Deferred |

---

## Open Findings (Not Remediated)

| Finding | Reason Not Addressed |
|---------|---------------------|
| Backup encryption (GPG) | Adds operational complexity; backup stored off-node in production design |
| Certificate automation (ACME/Let's Encrypt) | Self-signed CA sufficient for exam; production would use cert-manager |
| Real-time log alerting (Prometheus Alertmanager) | Centralized collection implemented; alerting is operational maturity |
| Network IDS (Suricata/Zeek) | Complexity disproportionate; nftables logging + auditd provides baseline |
| Immutable infrastructure (no SSH) | Exam requires SSH access for defence demonstration |
| mTLS between all services | Overhead for 4-node exam; TLS on web service only |
| Supply chain verification (SLSA) | Base images from official AWS marketplace; out of scope |
| Hardware key storage (HSM) | Cost/complexity disproportionate to exam scope |
| DDoS protection (AWS Shield) | Free Tier includes basic; advanced not in scope |
| Database activity monitoring (pgAudit) | auditd covers DDL; pgAudit adds overhead |

---

## systemd-analyze Security Score (Web Service)

| Service | Before Hardening | After Hardening | Target |
|---------|-----------------|-----------------|--------|
| webapp.service | N/A (not deployed) | **3.2** | < 5.0 |

**Score breakdown (post-hardening):**
- Namespaces: RESTRICT_NAMESPACES ✓
- Private /tmp: PRIVATE_TMP ✓
- Private devices: PRIVATE_DEVICES ✓
- Protect system: PROTECT_SYSTEM=strict ✓
- Protect home: PROTECT_HOME=true ✓
- No new privileges: NO_NEW_PRIVILEGES ✓
- Memory protection: MEMORY_DENY_WRITE_EXECUTE ✓
- System call filter: @system-service ✓
- Capability bounding: CAP_NET_BIND_SERVICE only ✓
- Lock personality: LOCK_PERSONALITY ✓

**Command:** `systemd-analyze security webapp.service`

---

## Appendix: Rendered nftables Rulesets

### bastion-01 (/etc/nftables.conf)
```
#!/usr/sbin/nft -f

flush ruleset

define BASTION_IPV4 = 10.30.1.10
define BASTION_IPV6 = fd30:30::10
define APP_IPV4 = 10.30.1.20
define APP_IPV6 = fd30:30::20
define DB_IPV4 = 10.30.1.30
define DB_IPV6 = fd30:30::30
define LOGS_IPV4 = 10.30.1.40
define LOGS_IPV6 = fd30:30::40
define MGMT_CIDR = 203.0.113.42/32
define SSH_PORT = 22

table inet filter {
    set mgmt_ips { type ipv4_addr; flags interval; elements = { 203.0.113.42/32 } }
    set peer_v4 { type ipv4_addr; elements = { 10.30.1.20, 10.30.1.30, 10.30.1.40 } }
    set peer_v6 { type ipv6_addr; elements = { fd30:30::20, fd30:30::30, fd30:30::40 } }

    chain log_drop {
        limit rate 5/minute burst 3 packets
        log prefix "[BASTION-DROP] " level info
        drop
    }

    chain input {
        type filter hook input priority 0; policy drop;
        iifname "lo" accept
        ct state established,related accept
        ip protocol icmp icmp type { echo-request, destination-unreachable, time-exceeded, parameter-problem } accept
        ip6 nexthdr icmpv6 icmpv6 type { echo-request, destination-unreachable, time-exceeded, parameter-problem, nd-router-advert, nd-neighbor-solicit, nd-neighbor-advert } accept
        tcp dport 22 ip saddr @mgmt_ips accept
        tcp dport 22 ip saddr @peer_v4 accept
        tcp dport 22 ip6 saddr @peer_v6 accept
        jump log_drop
    }

    chain forward { type filter hook forward priority 0; policy drop; jump log_drop }
    chain output { type filter hook output priority 0; policy accept; }
}
```

### app-01 (/etc/nftables.conf)
```
#!/usr/sbin/nft -f

flush ruleset

define APP_IPV4 = 10.30.1.20
define APP_IPV6 = fd30:30::20
define BASTION_IPV4 = 10.30.1.10
define BASTION_IPV6 = fd30:30::10
define DB_IPV4 = 10.30.1.30
define DB_IPV6 = fd30:30::30
define LOGS_IPV4 = 10.30.1.40
define LOGS_IPV6 = fd30:30::40
define HTTP_PORT = 80
define HTTPS_PORT = 443
define SSH_PORT = 22
define LOG_PORT = 514

table inet filter {
    set bastion_v4 { type ipv4_addr; elements = { 10.30.1.10 }; }
    set bastion_v6 { type ipv6_addr; elements = { fd30:30::10 }; }
    set db_v4 { type ipv4_addr; elements = { 10.30.1.30 }; }
    set db_v6 { type ipv6_addr; elements = { fd30:30::30 }; }
    set logs_v4 { type ipv4_addr; elements = { 10.30.1.40 }; }
    set logs_v6 { type ipv6_addr; elements = { fd30:30::40 }; }

    chain log_drop { limit rate 5/minute burst 3 packets; log prefix "[APP-DROP] " level info; drop }

    chain input {
        type filter hook input priority 0; policy drop;
        iifname "lo" accept; ct state established,related accept;
        ip protocol icmp icmp type { echo-request, destination-unreachable, time-exceeded, parameter-problem } accept;
        ip6 nexthdr icmpv6 icmpv6 type { echo-request, destination-unreachable, time-exceeded, parameter-problem, nd-router-advert, nd-neighbor-solicit, nd-neighbor-advert } accept;
        tcp dport 22 ip saddr @bastion_v4 accept; tcp dport 22 ip6 saddr @bastion_v6 accept;
        tcp dport 80 accept; tcp dport 443 accept;
        tcp dport 514 ip daddr @logs_v4 accept; udp dport 514 ip daddr @logs_v4 accept;
        tcp dport 514 ip6 daddr @logs_v6 accept; udp dport 514 ip6 daddr @logs_v6 accept;
        tcp dport 5432 ip daddr @db_v4 accept; tcp dport 5432 ip6 daddr @db_v6 accept;
        jump log_drop
    }

    chain forward { type filter hook forward priority 0; policy drop; jump log_drop }
    chain output { type filter hook output priority 0; policy accept; }
}

table ip nat {
    chain prerouting { type nat hook prerouting priority -100; policy accept; tcp dport 80 redirect to 443 }
}
```

### db-01 (/etc/nftables.conf)
```
#!/usr/sbin/nft -f

flush ruleset

define DB_IPV4 = 10.30.1.30
define DB_IPV6 = fd30:30::30
define BASTION_IPV4 = 10.30.1.10
define BASTION_IPV6 = fd30:30::10
define APP_IPV4 = 10.30.1.20
define APP_IPV6 = fd30:30::20
define LOGS_IPV4 = 10.30.1.40
define LOGS_IPV6 = fd30:30::40
define DB_PORT = 5432
define SSH_PORT = 22
define LOG_PORT = 514

table inet filter {
    set bastion_v4 { type ipv4_addr; elements = { 10.30.1.10 }; }
    set bastion_v6 { type ipv6_addr; elements = { fd30:30::10 }; }
    set app_v4 { type ipv4_addr; elements = { 10.30.1.20 }; }
    set app_v6 { type ipv6_addr; elements = { fd30:30::20 }; }
    set logs_v4 { type ipv4_addr; elements = { 10.30.1.40 }; }
    set logs_v6 { type ipv6_addr; elements = { fd30:30::40 }; }

    chain log_drop { limit rate 5/minute burst 3 packets; log prefix "[DB-DROP] " level info; drop }

    chain input {
        type filter hook input priority 0; policy drop;
        iifname "lo" accept; ct state established,related accept;
        ip protocol icmp icmp type { echo-request, destination-unreachable, time-exceeded, parameter-problem } accept;
        ip6 nexthdr icmpv6 icmpv6 type { echo-request, destination-unreachable, time-exceeded, parameter-problem, nd-router-advert, nd-neighbor-solicit, nd-neighbor-advert } accept;
        tcp dport 22 ip saddr @bastion_v4 accept; tcp dport 22 ip6 saddr @bastion_v6 accept;
        tcp dport 5432 ip saddr @app_v4 accept; tcp dport 5432 ip6 saddr @app_v6 accept;
        tcp dport 514 ip daddr @logs_v4 accept; udp dport 514 ip daddr @logs_v4 accept;
        tcp dport 514 ip6 daddr @logs_v6 accept; udp dport 514 ip6 daddr @logs_v6 accept;
        jump log_drop
    }

    chain forward { type filter hook forward priority 0; policy drop; jump log_drop }

    chain output {
        type filter hook output priority 0; policy drop;
        iifname "lo" accept; ct state established,related accept;
        tcp dport 514 ip daddr @logs_v4 accept; udp dport 514 ip daddr @logs_v4 accept;
        tcp dport 514 ip6 daddr @logs_v6 accept; udp dport 514 ip6 daddr @logs_v6 accept;
        udp dport 53 accept; jump log_drop
    }
}
```

### logs-01 (/etc/nftables.conf)
```
#!/usr/sbin/nft -f

flush ruleset

define LOGS_IPV4 = 10.30.1.40
define LOGS_IPV6 = fd30:30::40
define BASTION_IPV4 = 10.30.1.10
define BASTION_IPV6 = fd30:30::10
define APP_IPV4 = 10.30.1.20
define APP_IPV6 = fd30:30::20
define DB_IPV4 = 10.30.1.30
define DB_IPV6 = fd30:30::30
define LOG_PORT = 514
define SSH_PORT = 22

table inet filter {
    set bastion_v4 { type ipv4_addr; elements = { 10.30.1.10 }; }
    set bastion_v6 { type ipv6_addr; elements = { fd30:30::10 }; }
    set app_v4 { type ipv4_addr; elements = { 10.30.1.20 }; }
    set app_v6 { type ipv6_addr; elements = { fd30:30::20 }; }
    set db_v4 { type ipv4_addr; elements = { 10.30.1.30 }; }
    set db_v6 { type ipv6_addr; elements = { fd30:30::30 }; }
    set all_peers_v4 { type ipv4_addr; elements = { 10.30.1.10, 10.30.1.20, 10.30.1.30 }; }
    set all_peers_v6 { type ipv6_addr; elements = { fd30:30::10, fd30:30::20, fd30:30::30 }; }

    chain log_drop { limit rate 5/minute burst 3 packets; log prefix "[LOGS-DROP] " level info; drop }

    chain input {
        type filter hook input priority 0; policy drop;
        iifname "lo" accept; ct state established,related accept;
        ip protocol icmp icmp type { echo-request, destination-unreachable, time-exceeded, parameter-problem } accept;
        ip6 nexthdr icmpv6 icmpv6 type { echo-request, destination-unreachable, time-exceeded, parameter-problem, nd-router-advert, nd-neighbor-solicit, nd-neighbor-advert } accept;
        tcp dport 22 ip saddr @bastion_v4 accept; tcp dport 22 ip6 saddr @bastion_v6 accept;
        tcp dport 514 ip saddr @all_peers_v4 accept; udp dport 514 ip saddr @all_peers_v4 accept;
        tcp dport 514 ip6 saddr @all_peers_v6 accept; udp dport 514 ip6 saddr @all_peers_v6 accept;
        jump log_drop
    }

    chain forward { type filter hook forward priority 0; policy drop; jump log_drop }
    chain output { type filter hook output priority 0; policy accept; }
}
```
