terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws    = { source = "hashicorp/aws", version = "~> 5.0" }
    random = { source = "hashicorp/random", version = "~> 3.6" }
  }
}

provider "aws" {
  region = "ap-south-1"
  default_tags {
    tags = {
      Customer    = var.customer_name
      Environment = "staging"
      ManagedBy   = "Terraform-Deployment-Factory"
      Owner       = "Infra-Deployment-Team"
    }
  }
}

provider "random" {}

variable "customer_name" {
  type    = string
  default = "acme-corp"
}

module "networking" {
  source        = "../../modules/networking"
  vpc_cidr      = "10.15.0.0/16"
  customer_name = var.customer_name
}

module "compute" {
  source            = "../../modules/compute"
  customer_name     = var.customer_name
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  app_subnet_ids    = module.networking.app_subnet_ids
  alb_sg_id         = module.networking.alb_sg_id
  app_sg_id         = module.networking.app_sg_id
}

module "data_dr" {
  source        = "../../modules/data-dr"
  customer_name = var.customer_name
  db_subnet_ids = module.networking.db_subnet_ids
  db_sg_id      = module.networking.db_sg_id
}

module "observability" {
  source         = "../../modules/observability"
  customer_name  = var.customer_name
  alb_arn_suffix = module.compute.alb_arn_suffix
}
