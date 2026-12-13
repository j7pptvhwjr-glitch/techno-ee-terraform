variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID"
}

variable "key_pair_name" {
  type        = string
  description = "Key pair name"
}

variable "admin_username" {
  type        = string
  description = "Admin username"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key"
}

variable "hostname" {
  type        = string
  description = "Node hostname"
}

variable "os_family" {
  type        = string
  description = "OS family: ubuntu or rocky"
  validation {
    condition     = contains(["ubuntu", "rocky"], var.os_family)
    error_message = "os_family must be ubuntu or rocky."
  }
}

variable "ami_id" {
  type        = string
  description = "AMI ID"
}

variable "instance_type" {
  type        = string
  description = "Instance type"
}

variable "private_ipv4" {
  type        = string
  description = "Fixed private IPv4 address"
}

variable "private_ipv6" {
  type        = string
  description = "Fixed private IPv6 address"
}

variable "has_public_ip" {
  type        = bool
  description = "Whether node gets a public IP"
}

variable "role" {
  type        = string
  description = "Node role: bastion, app, db, logs"
  validation {
    condition     = contains(["bastion", "app", "db", "logs"], var.role)
    error_message = "role must be bastion, app, db, or logs."
  }
}

variable "security_group_id" {
  type        = string
  description = "Security group ID"
}

variable "mgmt_cidr" {
  type        = string
  description = "Management CIDR for bastion SSH"
}

variable "db_port" {
  type        = number
  description = "Database port"
}

variable "log_ingest_port" {
  type        = number
  description = "Log ingest port"
}

variable "https_port" {
  type        = number
  description = "HTTPS port"
}

variable "http_port" {
  type        = number
  description = "HTTP port"
}

variable "ssh_port" {
  type        = number
  description = "SSH port"
}

variable "peer_addresses" {
  type = object({
    bastion_ipv4 = string
    app_ipv4     = string
    db_ipv4      = string
    logs_ipv4    = string
    bastion_ipv6 = string
    app_ipv6     = string
    db_ipv6      = string
    logs_ipv6    = string
  })
  description = "Peer node addresses for nftables templates"
}
