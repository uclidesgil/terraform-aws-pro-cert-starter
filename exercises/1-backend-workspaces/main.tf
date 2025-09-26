terraform {
  required_version = ">= 1.6.0"
  backend "s3" {}
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" { type = string }
variable "cidr_dev" { type = string, default = "10.20.0.0/24" }
variable "cidr_stage" { type = string, default = "10.21.0.0/24" }
variable "cidr_prod" { type = string, default = "10.22.0.0/24" }

locals {
  cidr = terraform.workspace == "prod" ? var.cidr_prod : terraform.workspace == "stage" ? var.cidr_stage : var.cidr_dev
}

module "vpc" {
  source     = "../../modules/vpc"
  name       = "ws-demo"
  cidr_block = local.cidr
  az_count   = 2
  enable_nat = false
  tags       = { env = terraform.workspace, owner = "uclides" }
}

output "vpc_id" { value = module.vpc.vpc_id }
