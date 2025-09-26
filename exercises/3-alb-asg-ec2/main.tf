provider "aws" { region = var.region }

module "vpc" {
  source     = "../../modules/vpc"
  name       = "svc"
  cidr_block = "10.30.0.0/16"
  az_count   = 2
  enable_nat = true
  tags       = { env = "dev", owner = "uclides" }
}

module "svc" {
  source              = "../../modules/service_web"
  name                = "web"
  vpc_id              = module.vpc.vpc_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  private_subnet_ids  = module.vpc.private_subnet_ids
  instance_type       = "t3.micro"
  ami_id              = var.ami_id
  tags                = { env = "dev", owner = "uclides" }
}

variable "region" { type = string }
variable "ami_id" { type = string }
output "alb_dns" { value = module.svc.alb_dns_name }
