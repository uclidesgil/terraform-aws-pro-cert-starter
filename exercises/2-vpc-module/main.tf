provider "aws" { region = var.region }

module "vpc" {
  source     = "../../modules/vpc"
  name       = var.name
  cidr_block = var.cidr_block
  az_count   = var.az_count
  enable_nat = var.enable_nat
  tags       = var.tags
}

variable "region" { type = string }
variable "name" { type = string }
variable "cidr_block" { type = string }
variable "az_count" { type = number }
variable "enable_nat" { type = bool }
variable "tags" { type = map(string), default = {} }

output "vpc_id" { value = module.vpc.vpc_id }
