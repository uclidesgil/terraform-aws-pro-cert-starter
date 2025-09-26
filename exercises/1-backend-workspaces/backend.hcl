# Rellena con los valores del script bootstrap o tus propios
bucket         = "tu-bucket-terraform-state"
key            = "global/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-locks"
encrypt        = true
