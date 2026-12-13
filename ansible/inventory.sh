#!/usr/bin/env bash
# Dynamic Ansible inventory generated from Terraform outputs
# Usage: ./inventory.sh [--list|--host <hostname>]

set -euo pipefail

TERRAFORM_DIR="${TERRAFORM_DIR:-../terraform}"

# Get Terraform outputs as JSON
get_tf_output() {
    cd "$TERRAFORM_DIR" && terraform output -json "$1" 2>/dev/null
}

# Main inventory structure
generate_inventory() {
    local node_details
    node_details=$(get_tf_output node_details)
    
    if [[ -z "$node_details" || "$node_details" == "null" ]]; then
        echo '{"_meta": {"hostvars": {}}}'
        return
    fi

    # Build inventory using jq
    echo "$node_details" | jq -r '
    {
        all: {
            hosts: [],
            children: ["bastion", "app", "db", "logs", "ubuntu_nodes", "rocky_nodes"]
        },
        bastion: { hosts: [] },
        app: { hosts: [] },
        db: { hosts: [] },
        logs: { hosts: [] },
        ubuntu_nodes: { hosts: [] },
        rocky_nodes: { hosts: [] },
        _meta: { hostvars: {} }
    }
    | .all.hosts = [.bastion.hosts[], .app.hosts[], .db.hosts[], .logs.hosts[]]
    | .bastion.hosts = (to_entries[] | select(.value.role == "bastion") | .value.hostname)
    | .app.hosts = (to_entries[] | select(.value.role == "app") | .value.hostname)
    | .db.hosts = (to_entries[] | select(.value.role == "db") | .value.hostname)
    | .logs.hosts = (to_entries[] | select(.value.role == "logs") | .value.hostname)
    | .ubuntu_nodes.hosts = (to_entries[] | select(.value.os_family == "ubuntu") | .value.hostname)
    | .rocky_nodes.hosts = (to_entries[] | select(.value.os_family == "rocky") | .value.hostname)
    | ._meta.hostvars = (to_entries | map({(.value.hostname): {
        ansible_host: (if .value.public_ipv4 != null then .value.public_ipv4 else .value.private_ipv4 end),
        ansible_user: "sysadmin",
        private_ipv4: .value.private_ipv4,
        private_ipv6: .value.private_ipv6,
        public_ipv4: .value.public_ipv4,
        public_dns: .value.public_dns,
        role: .value.role,
        os_family: .value.os_family,
        instance_id: .value.instance_id
    }}) | add)
    '
}

# Host-specific variables
generate_hostvars() {
    local hostname="$1"
    local node_details
    node_details=$(get_tf_output node_details)
    
    echo "$node_details" | jq -r --arg hn "$hostname" '
    to_entries[] | select(.value.hostname == $hn) | {
        ansible_host: (if .value.public_ipv4 != null then .value.public_ipv4 else .value.private_ipv4 end),
        ansible_user: "sysadmin",
        private_ipv4: .value.private_ipv4,
        private_ipv6: .value.private_ipv6,
        public_ipv4: .value.public_ipv4,
        public_dns: .value.public_dns,
        role: .value.role,
        os_family: .value.os_family,
        instance_id: .value.instance_id
    }
    '
}

case "${1:-}" in
    --list)
        generate_inventory
        ;;
    --host)
        generate_hostvars "$2"
        ;;
    *)
        echo "Usage: $0 [--list|--host <hostname>]" >&2
        exit 1
        ;;
esac
