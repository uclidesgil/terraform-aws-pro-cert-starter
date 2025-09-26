terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source = "hashicorp/random"
      version = ">= 3.6"
    }
  }
}

provider "aws" { region = var.region }
provider "random" {}

resource "random_password" "db" {
  length           = 16
  special          = true
  override_characters = "!@#%^*-_+"
}

resource "aws_secretsmanager_secret" "db" {
  name = "${var.name}/db/password"
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id     = aws_secretsmanager_secret.db.id
  secret_string = random_password.db.result
}

module "vpc" {
  source     = "../../modules/vpc"
  name       = var.name
  cidr_block = "10.40.0.0/16"
  az_count   = 2
  enable_nat = true
  tags       = var.tags
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db-subnets"
  subnet_ids = module.vpc.private_subnet_ids
  tags       = var.tags
}

resource "aws_security_group" "db" {
  name        = "${var.name}-db-sg"
  vpc_id      = module.vpc.vpc_id
  ingress { from_port = 3306 to_port = 3306 protocol = "tcp" cidr_blocks = ["10.0.0.0/8"] }
  egress  { from_port = 0 to_port = 0 protocol = "-1" cidr_blocks = ["0.0.0.0/0"] }
  tags = var.tags
}

resource "aws_db_instance" "this" {
  identifier              = "${var.name}-mysql"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = random_password.db.result
  allocated_storage       = 20
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = [aws_security_group.db.id]
  skip_final_snapshot     = true
  publicly_accessible     = false
  deletion_protection     = false
  multi_az                = false
  storage_encrypted       = true
  tags = var.tags
}

variable "name" { type = string, default = "rds-lab" }
variable "region" { type = string }
variable "tags" { type = map(string), default = { env = "dev", owner = "uclides" } }
output "secret_arn" { value = aws_secretsmanager_secret.db.arn }
