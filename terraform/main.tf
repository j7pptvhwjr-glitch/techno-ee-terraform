# VPC with IPv4 and IPv6
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr_v4
  ipv6_cidr_block      = var.vpc_cidr_v6
  assign_generated_ipv6_cidr_block = false
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "linux-ii-vpc"
  }
}

# Subnet with IPv4 and IPv6
resource "aws_subnet" "main" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.subnet_cidr_v4
  ipv6_cidr_block   = var.subnet_cidr_v6
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "linux-ii-subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "linux-ii-igw"
  }
}

# Route Table for public access
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  route {
    ipv6_cidr_block = "::/0"
    gateway_id      = aws_internet_gateway.main.id
  }

  tags = {
    Name = "linux-ii-public-rt"
  }
}

resource "aws_route_table_association" "main" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.public.id
}

# Security Groups - Provider-level (minimal, defense in depth)
# Bastion: SSH from mgmt_cidr only
resource "aws_security_group" "bastion" {
  name        = "linux-ii-bastion-sg"
  description = "Bastion host - SSH from mgmt_cidr only"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = var.ssh_port
    to_port     = var.ssh_port
    protocol    = "tcp"
    cidr_blocks = [var.mgmt_cidr]
    ipv6_cidr_blocks = can(cidrhost(var.mgmt_cidr, 0)) ? [var.mgmt_cidr] : []
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "linux-ii-bastion-sg"
  }
}

# App: HTTPS from anywhere, SSH from bastion only
resource "aws_security_group" "app" {
  name        = "linux-ii-app-sg"
  description = "App server - HTTPS from anywhere, SSH from bastion"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = var.http_port
    to_port     = var.http_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  ingress {
    from_port   = var.https_port
    to_port     = var.https_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  # SSH from bastion only (referenced via security group)
  ingress {
    from_port       = var.ssh_port
    to_port         = var.ssh_port
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "linux-ii-app-sg"
  }
}

# DB: PostgreSQL from app only, SSH from bastion only, NO internet egress
resource "aws_security_group" "db" {
  name        = "linux-ii-db-sg"
  description = "Database - PostgreSQL from app, SSH from bastion, no internet"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  ingress {
    from_port       = var.ssh_port
    to_port         = var.ssh_port
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  # NO egress to internet - db cannot reach internet
  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    security_groups = [aws_security_group.app.id, aws_security_group.bastion.id]
  }

  tags = {
    Name = "linux-ii-db-sg"
  }
}

# Logs: rsyslog from other three nodes, SSH from bastion
resource "aws_security_group" "logs" {
  name        = "linux-ii-logs-sg"
  description = "Log collector - rsyslog from nodes, SSH from bastion"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = var.log_ingest_port
    to_port         = var.log_ingest_port
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id, aws_security_group.app.id, aws_security_group.db.id]
  }

  ingress {
    from_port       = var.log_ingest_port
    to_port         = var.log_ingest_port
    protocol        = "udp"
    security_groups = [aws_security_group.bastion.id, aws_security_group.app.id, aws_security_group.db.id]
  }

  ingress {
    from_port       = var.ssh_port
    to_port         = var.ssh_port
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "linux-ii-logs-sg"
  }
}

# Key pair for all nodes
resource "aws_key_pair" "main" {
  key_name   = var.key_pair_name
  public_key = var.ssh_public_key
}

# Call node module four times with for_each
module "node" {
  source = "./modules/node"

  for_each = var.node_definitions

  # Provider-level config
  vpc_id             = aws_vpc.main.id
  subnet_id          = aws_subnet.main.id
  key_pair_name      = aws_key_pair.main.key_name
  admin_username     = var.admin_username
  ssh_public_key     = var.ssh_public_key

  # Node-specific config
  hostname           = each.value.hostname
  os_family          = each.value.os_family
  ami_id             = each.value.ami_id
  instance_type      = each.value.instance_type
  private_ipv4       = each.value.private_ipv4
  private_ipv6       = each.value.private_ipv6
  has_public_ip      = each.value.has_public_ip
  role               = each.value.role

  # Security group mapping
  security_group_id = lookup({
    bastion = aws_security_group.bastion.id
    app     = aws_security_group.app.id
    db      = aws_security_group.db.id
    logs    = aws_security_group.logs.id
  }, each.value.role)

  # Network config for templates
  mgmt_cidr       = var.mgmt_cidr
  db_port         = var.db_port
  log_ingest_port = var.log_ingest_port
  https_port      = var.https_port
  http_port       = var.http_port
  ssh_port        = var.ssh_port

  # Peer addresses for nftables templates
  peer_addresses = {
    bastion_ipv4 = lookup(var.node_definitions, "bastion", {}).private_ipv4
    app_ipv4     = lookup(var.node_definitions, "app", {}).private_ipv4
    db_ipv4      = lookup(var.node_definitions, "db", {}).private_ipv4
    logs_ipv4    = lookup(var.node_definitions, "logs", {}).private_ipv4
    bastion_ipv6 = lookup(var.node_definitions, "bastion", {}).private_ipv6
    app_ipv6     = lookup(var.node_definitions, "app", {}).private_ipv6
    db_ipv6      = lookup(var.node_definitions, "db", {}).private_ipv6
    logs_ipv6    = lookup(var.node_definitions, "logs", {}).private_ipv6
  }
}
