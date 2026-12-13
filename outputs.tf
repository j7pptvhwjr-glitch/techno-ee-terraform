output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = module.network.vpc_cidr
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.network.private_subnet_ids
}

output "availability_zones" {
  description = "Availability zones used"
  value       = module.network.availability_zones
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = module.compute.alb_dns_name
}

output "alb_zone_id" {
  description = "ALB hosted zone ID for Route53"
  value       = module.compute.alb_zone_id
}

output "alb_arn" {
  description = "ALB ARN"
  value       = module.compute.alb_arn
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.compute.asg_name
}

output "rds_endpoint" {
  description = "RDS endpoint"
  value       = module.storage.rds_endpoint
  sensitive   = true
}

output "rds_port" {
  description = "RDS port"
  value       = module.storage.rds_port
}

output "rds_arn" {
  description = "RDS ARN"
  value       = module.storage.rds_arn
}

output "s3_assets_bucket" {
  description = "S3 assets bucket name"
  value       = module.storage.s3_assets_bucket
}

output "bastion_public_ip" {
  description = "Bastion host public IP"
  value       = module.compute.bastion_public_ip
}

output "bastion_public_dns" {
  description = "Bastion host public DNS"
  value       = module.compute.bastion_public_dns
}

output "security_group_ids" {
  description = "Security group IDs"
  value = {
    alb     = module.security.alb_sg_id
    app     = module.security.app_sg_id
    bastion = module.security.bastion_sg_id
    rds     = module.security.rds_sg_id
  }
}

output "instance_profile_arn" {
  description = "EC2 instance profile ARN"
  value       = module.security.instance_profile_arn
}
