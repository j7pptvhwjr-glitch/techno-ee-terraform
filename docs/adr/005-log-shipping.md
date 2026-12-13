# ADR-005: Log Shipping Mechanism

## Status
Accepted

## Context
FR-31 requires bastion, app, and db to ship journal/syslog data to logs-01 over the private network.
FR-32 requires auditd rules covering /etc/shadow, /etc/sudoers, sudo execution.
FR-33 requires log data on logs-01 separated per source host and surviving sender reboot.

## Options Considered

### 1. rsyslog (TCP) — native, mature, in base install
**Pros:**
- Pre-installed on Ubuntu 24.04 and Rocky 9
- Native TCP/TLS support
- Reliable queuing (disk-assisted)
- Per-host file separation via templates
- systemd integration
- Low resource usage
- Familiar to Linux admins

**Cons:**
- Configuration syntax (RainerScript) can be complex
- No built-in log parsing/structuring
- TLS setup requires certificates
- Queue persistence needs explicit config

### 2. systemd-journal-remote (journal-upload)
**Pros:**
- Native systemd integration
- Structured logging preserved
- Authentication via SSL/TLS
- Automatic cursor tracking

**Cons:**
- Receiver (journal-remote) less common
- Rocky 9 may need additional packages
- Binary journal format less portable
- Less flexible filtering

### 3. Vector / Fluent Bit / Fluentd (modern agents)
**Pros:**
- Structured parsing (JSON, regex)
- Rich output plugins
- Metrics extraction
- Kubernetes-native

**Cons:**
- Additional packages not in base install
- Higher memory/CPU usage
- More complex configuration
- Overkill for 4-node syslog forwarding

### 4. Auditd dispatcher + rsyslog
**Pros:**
- auditd events sent via dispatcher
- Can forward to rsyslog then to logs-01
- Native audit integration

**Cons:**
- auditd dispatcher limited
- Double handling (auditd → dispatcher → rsyslog)
- Complexity

## Decision
**Option 1: rsyslog over TCP with disk-assisted queues.**

Configuration:
- Clients (bastion, app, db): `omfwd` with `queue.type="LinkedList"`, `queue.saveonshutdown="on"`, `action.resumeRetryCount="100"`
- Server (logs-01): `imtcp` on port 514, ruleset with `dynaFile` template per hostname
- Logrotate on logs-01 for retention/compression
- No TLS for exam (private network, nftables restricts to peer IPs); TLS documented as production enhancement

## Consequences
**Easy:**
- Zero additional packages
- Survives sender reboot (queue save on shutdown)
- Per-host separation automatic via `%HOSTNAME%`
- nftables restricts TCP 514 to known peer IPs
- Well-understood, debuggable

**Hard:**
- No encryption in transit (mitigated: private network + nftables)
- No authentication (mitigated: nftables source IP restriction)
- Manual certificate management for TLS
- Queue sizing needs tuning for high volume

**Would revisit if:**
- Compliance requires encryption in transit (add TLS)
- Multi-region / cross-VPC (use syslog TLS or Vector)
- Structured parsing needed (add Vector on logs-01)
- High volume (tune queue sizes, consider Kafka backend)
