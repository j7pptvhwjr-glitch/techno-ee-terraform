module "infra" {
  source = "../../"
  
  aws_region           = "eu-west-1"
  environment          = "dev"
  vpc_cidr             = "10.0.0.0/16"
  availability_zones   = ["eu-west-1a", "eu-west-1b"]
  
  instance_type        = "t3.micro"
  asg_min_size         = 1
  asg_max_size         = 2
  asg_desired_capacity = 1
  
  db_instance_class       = "db.t3.micro"
  db_allocated_storage    = 20
  db_max_allocated_storage = 50
  db_name                 = "technoee_dev"
  db_username             = var.db_username
  db_password             = var.db_password
  
  ssh_public_key     = var.ssh_public_key
  allowed_ssh_cidr   = "10.0.0.0/8"
  acm_certificate_arn = var.acm_certificate_arn
  alert_email        = var.alert_email
}
