terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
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