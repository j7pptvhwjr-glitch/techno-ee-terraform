# EC2 Instance
resource "aws_instance" "node" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_pair_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  # Fixed private IPv4
  private_ip = var.private_ipv4

  # Fixed private IPv6
  ipv6_address_count = 1
  ipv6_addresses     = [var.private_ipv6]

  # Public IP for bastion and app
  associate_public_ip_address = var.has_public_ip

  # Cloud-init user data from template
  user_data = templatefile("${path.module}/../templates/cloud-init.yaml.tftpl", {
    hostname        = var.hostname
    admin_username  = var.admin_username
    ssh_public_key  = var.ssh_public_key
    role            = var.role
    os_family       = var.os_family
    private_ipv4    = var.private_ipv4
    private_ipv6    = var.private_ipv6
    mgmt_cidr       = var.mgmt_cidr
    db_port         = var.db_port
    log_ingest_port = var.log_ingest_port
    https_port      = var.https_port
    http_port       = var.http_port
    ssh_port        = var.ssh_port
    peer_addresses  = var.peer_addresses
  })

  tags = {
    Name = var.hostname
    Role = var.role
    OS   = var.os_family
  }

  # Disable source/dest check for potential future routing needs
  source_dest_check = true

  # Disable API termination protection for exam purposes
  disable_api_termination = false
}

# Elastic IP for nodes that need public IP (bastion and app)
resource "aws_eip" "node" {
  count = var.has_public_ip ? 1 : 0
  instance = aws_instance.node.id
  vpc      = true

  tags = {
    Name = "${var.hostname}-eip"
    Role = var.role
  }
}

# Additional security group rules are handled at provider level in main.tf
# The nftables rules on the instances themselves provide the actual firewall
