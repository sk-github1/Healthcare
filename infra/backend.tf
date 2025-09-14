terraform {
  required_version = ">= 1.0"
  backend "s3" {
    bucket         = var.tfstate_bucket
    key            = "infra/medical-pipeline/terraform.tfstate"
    region         = var.region
    dynamodb_table = var.tfstate_lock_table
  }
}
