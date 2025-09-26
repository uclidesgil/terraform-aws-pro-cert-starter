provider "aws" {
  region = var.region
}

module "vpc" {
  source     = "../.."
  name       = "demo"
  cidr_block = "10.10.0.0/16"
  az_count   = 2
  enable_nat = false
  tags       = { env = "dev", owner = "you" }
}

variable "region" { type = string }
output "vpc_id" { value = module.vpc.vpc_id }
