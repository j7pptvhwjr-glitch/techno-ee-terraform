variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "environment" {
  type        = string
  description = "Environment name"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR block allowed for SSH access"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for EC2 access"
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags for all resources"
}
