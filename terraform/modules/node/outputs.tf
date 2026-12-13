output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.node.id
}

output "private_ipv4" {
  description = "Private IPv4 address"
  value       = aws_instance.node.private_ip
}

output "private_ipv6" {
  description = "Private IPv6 address"
  value       = aws_instance.node.ipv6_addresses[0]
}

output "public_ipv4" {
  description = "Public IPv4 address (if assigned)"
  value       = var.has_public_ip ? aws_eip.node[0].public_ip : null
}

output "public_dns" {
  description = "Public DNS name (if assigned)"
  value       = var.has_public_ip ? aws_instance.node.public_dns : null
}

output "hostname" {
  description = "Node hostname"
  value       = var.hostname
}

output "role" {
  description = "Node role"
  value       = var.role
}

output "os_family" {
  description = "OS family"
  value       = var.os_family
}
