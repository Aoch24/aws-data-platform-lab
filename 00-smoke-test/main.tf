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
  region = "us-east-2"
}

# Data sources: solo LEEN información, no crean nada
data "aws_caller_identity" "me" {}
data "aws_region" "current" {}

output "account_id" { value = data.aws_caller_identity.me.account_id }
output "arn"        { value = data.aws_caller_identity.me.arn }
output "region"     { value = data.aws_region.current.region }