variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnet IDs"
}

variable "alb_sg_id" {
  type        = string
  description = "ALB security group ID"
}

variable "app_sg_id" {
  type        = string
  description = "App security group ID"
}

variable "bastion_sg_id" {
  type        = string
  description = "Bastion security group ID"
}

variable "instance_profile_arn" {
  type        = string
  description = "EC2 instance profile ARN"
}

variable "instance_profile_name" {
  type        = string
  description = "EC2 instance profile name"
}

variable "key_pair_name" {
  type        = string
  description = "Key pair name"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key"
}

variable "rds_endpoint" {
  type        = string
  description = "RDS endpoint"
}

variable "db_name" {
  type        = string
  description = "Database name"
}

variable "db_username" {
  type        = string
  description = "Database username"
}

variable "db_password" {
  type        = string
  description = "Database password"
  sensitive   = true
}

variable "s3_bucket" {
  type        = string
  description = "S3 bucket for assets/logs"
}

variable "acm_certificate_arn" {
  type        = string
  description = "ACM certificate ARN for HTTPS"
  default     = ""
}

variable "asg_min_size" {
  type        = number
  description = "ASG minimum size"
}

variable "asg_max_size" {
  type        = number
  description = "ASG maximum size"
}

variable "asg_desired_capacity" {
  type        = number
  description = "ASG desired capacity"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
}

variable "environment" {
  type        = string
  description = "Environment name"
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags for all resources"
}
