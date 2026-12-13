output "node_details" {
  description = "Details of all four nodes for Ansible inventory"
  value = {
    for k, v in module.node : k => {
      hostname      = v.hostname
      role          = v.role
      os_family     = v.os_family
      private_ipv4  = v.private_ipv4
      private_ipv6  = v.private_ipv6
      public_ipv4   = v.public_ipv4
      public_dns    = v.public_dns
      instance_id   = v.instance_id
    }
  }
}

output "bastion_public_ip" {
  description = "Bastion public IP for SSH access"
  value       = module.node["bastion"].public_ipv4
}

output "bastion_public_dns" {
  description = "Bastion public DNS"
  value       = module.node["bastion"].public_dns
}

output "app_public_ip" {
  description = "App public IP for HTTPS"
  value       = module.node["app"].public_ipv4
}

output "app_public_dns" {
  description = "App public DNS"
  value       = module.node["app"].public_dns
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "subnet_id" {
  description = "Subnet ID"
  value       = aws_subnet.main.id
}

output "ssh_key_name" {
  description = "SSH key pair name"
  value       = aws_key_pair.main.key_name
}
