module "infra" {
  source = "../../"
  
  aws_region           = "eu-west-1"
  environment          = "staging"
  vpc_cidr             = "10.1.0.0/16"
  availability_zones   = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
  
  instance_type        = "t3.small"
  asg_min_size         = 2
  asg_max_size         = 4
  asg_desired_capacity = 2
  
  db_instance_class       = "db.t3.small"
  db_allocated_storage    = 50
  db_max_allocated_storage = 200
  db_name                 = "technoee_staging"
  db_username             = var.db_username
  db_password             = var.db_password
  
  ssh_public_key     = var.ssh_public_key
  allowed_ssh_cidr   = "10.0.0.0/8"
  acm_certificate_arn = var.acm_certificate_arn
  alert_email        = var.alert_email
}
