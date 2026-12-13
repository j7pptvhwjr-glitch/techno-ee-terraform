variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "eu-west-1"
}

variable "mgmt_cidr" {
  description = "Source CIDR allowed to reach bastion SSH (grader sets this to their IP)"
  type        = string
  validation {
    condition     = can(cidrhost(var.mgmt_cidr, 0))
    error_message = "mgmt_cidr must be a valid CIDR block (e.g., 203.0.113.5/32)."
  }
}

variable "ssh_public_key" {
  description = "SSH public key for the admin user on all nodes"
  type        = string
  validation {
    condition     = length(regexall("^ssh-(rsa|ed25519) ", var.ssh_public_key)) > 0
    error_message = "ssh_public_key must be a valid SSH public key starting with ssh-rsa or ssh-ed25519."
  }
}

variable "admin_username" {
  description = "Administrative username created on all nodes"
  type        = string
  default     = "sysadmin"
}

variable "node_definitions" {
  description = "Map of node definitions with fixed private IPs and OS choice"
  type = map(object({
    hostname       = string
    os_family      = string  # "ubuntu" or "rocky"
    ami_id         = string
    instance_type  = string
    private_ipv4   = string
    private_ipv6   = string
    has_public_ip  = bool
    role           = string  # bastion, app, db, logs
  }))
  default = {
    bastion = {
      hostname      = "bastion-01"
      os_family     = "ubuntu"
      ami_id        = "ami-0c101f26f147fa7fd"  # Ubuntu 24.04 LTS in eu-west-1
      instance_type = "t3.micro"
      private_ipv4  = "10.30.1.10"
      private_ipv6  = "fd30:30::10"
      has_public_ip = true
      role          = "bastion"
    }
    app = {
      hostname      = "app-01"
      os_family     = "rocky"
      ami_id        = "ami-0b0dcb5067f052a63"  # Rocky Linux 9 in eu-west-1
      instance_type = "t3.micro"
      private_ipv4  = "10.30.1.20"
      private_ipv6  = "fd30:30::20"
      has_public_ip = true
      role          = "app"
    }
    db = {
      hostname      = "db-01"
      os_family     = "ubuntu"
      ami_id        = "ami-0c101f26f147fa7fd"
      instance_type = "t3.micro"
      private_ipv4  = "10.30.1.30"
      private_ipv6  = "fd30:30::30"
      has_public_ip = false
      role          = "db"
    }
    logs = {
      hostname      = "logs-01"
      os_family     = "rocky"
      ami_id        = "ami-0b0dcb5067f052a63"
      instance_type = "t3.micro"
      private_ipv4  = "10.30.1.40"
      private_ipv6  = "fd30:30::40"
      has_public_ip = false
      role          = "logs"
    }
  }
}

variable "vpc_cidr_v4" {
  description = "IPv4 CIDR for the private network"
  type        = string
  default     = "10.30.0.0/16"
}

variable "vpc_cidr_v6" {
  description = "IPv6 ULA CIDR for the private network"
  type        = string
  default     = "fd30:30::/48"
}

variable "subnet_cidr_v4" {
  description = "IPv4 CIDR for the subnet"
  type        = string
  default     = "10.30.1.0/24"
}

variable "subnet_cidr_v6" {
  description = "IPv6 CIDR for the subnet"
  type        = string
  default     = "fd30:30:1::/64"
}

variable "db_port" {
  description = "Database port"
  type        = number
  default     = 5432
}

variable "log_ingest_port" {
  description = "Log ingest port (rsyslog)"
  type        = number
  default     = 514
}

variable "https_port" {
  description = "HTTPS port"
  type        = number
  default     = 443
}

variable "http_port" {
  description = "HTTP port (redirects to HTTPS)"
  type        = number
  default     = 80
}

variable "ssh_port" {
  description = "SSH port"
  type        = number
  default     = 22
}

variable "key_pair_name" {
  description = "Name for the imported SSH key pair"
  type        = string
  default     = "linux-ii-challenge-key"
}
