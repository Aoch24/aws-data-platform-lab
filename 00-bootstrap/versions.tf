terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
    backend "s3" {
    bucket       = "tfstate-363687602807-us-east-2"
    key          = "00-bootstrap/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region

  # Etiquetas que se agregan automáticamente a TODOS los recursos
  default_tags {
    tags = {
      project    = "aws-data-platform-lab"
      component  = "00-bootstrap"
      managed_by = "terraform"
    }
  }
}