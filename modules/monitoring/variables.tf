variable "asg_name" {
  type        = string
  description = "Auto Scaling Group name"
}

variable "db_identifier" {
  type        = string
  description = "RDS instance identifier"
}

variable "alb_name" {
  type        = string
  description = "ALB name"
}

variable "alb_arn" {
  type        = string
  description = "ALB ARN"
}

variable "aws_region" {
  type        = string
  description = "AWS region"
}

variable "alert_email" {
  type        = string
  description = "Email for CloudWatch alerts"
}

variable "asg_max_size" {
  type        = number
  description = "ASG maximum size"
  default     = 3
}

variable "environment" {
  type        = string
  description = "Environment name"
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags for all resources"
}
