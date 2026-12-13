module "network" {
  source = "./modules/network"
  
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  environment        = var.environment
  common_tags = {
    Environment = var.environment
    Project     = "techno-ee"
  }
}

module "security" {
  source = "./modules/security"
  
  vpc_id              = module.network.vpc_id
  environment         = var.environment
  allowed_ssh_cidr    = var.allowed_ssh_cidr
  ssh_public_key      = var.ssh_public_key
  common_tags = {
    Environment = var.environment
    Project     = "techno-ee"
  }
}

module "compute" {
  source = "./modules/compute"
  
  vpc_id                  = module.network.vpc_id
  private_subnet_ids      = module.network.private_subnet_ids
  public_subnet_ids       = module.network.public_subnet_ids
  alb_sg_id               = module.security.alb_sg_id
  app_sg_id               = module.security.app_sg_id
  bastion_sg_id           = module.security.bastion_sg_id
  instance_profile_arn    = module.security.instance_profile_arn
  ssh_public_key          = var.ssh_public_key
  rds_endpoint            = module.storage.rds_endpoint
  db_name                 = var.db_name
  db_username             = var.db_username
  db_password             = var.db_password
  acm_certificate_arn     = var.acm_certificate_arn
  asg_min_size            = var.asg_min_size
  asg_max_size            = var.asg_max_size
  asg_desired_capacity    = var.asg_desired_capacity
  instance_type           = var.instance_type
  environment             = var.environment
  common_tags = {
    Environment = var.environment
    Project     = "techno-ee"
  }
}

module "storage" {
  source = "./modules/storage"
  
  vpc_id                 = module.network.vpc_id
  private_subnet_ids     = module.network.private_subnet_ids
  rds_sg_id              = module.security.rds_sg_id
  db_name                = var.db_name
  db_username            = var.db_username
  db_password            = var.db_password
  db_instance_class      = var.db_instance_class
  db_allocated_storage   = var.db_allocated_storage
  db_max_allocated_storage = var.db_max_allocated_storage
  project_name           = "techno-ee"
  environment            = var.environment
  common_tags = {
    Environment = var.environment
    Project     = "techno-ee"
  }
}

module "monitoring" {
  source = "./modules/monitoring"
  
  asg_name        = module.compute.asg_name
  db_identifier   = module.storage.db_identifier
  alb_name        = module.compute.alb_name
  alb_arn         = module.compute.alb_arn
  aws_region      = var.aws_region
  alert_email     = var.alert_email
  environment     = var.environment
  common_tags = {
    Environment = var.environment
    Project     = "techno-ee"
  }
}
