variable "db_username" {
  type        = string
  description = "Database master username"
  default     = "admin"
}

variable "db_password" {
  type        = string
  description = "Database master password"
  sensitive   = true
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for EC2 access"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR block allowed for SSH access"
  default     = "10.0.0.0/8"
}

variable "acm_certificate_arn" {
  type        = string
  description = "ACM certificate ARN for HTTPS"
  default     = ""
}

variable "alert_email" {
  type        = string
  description = "Email for CloudWatch alerts"
}
