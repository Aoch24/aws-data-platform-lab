# Lee el número de cuenta (igual que en el smoke test)
data "aws_caller_identity" "me" {}

locals {
  state_bucket_name = "tfstate-${data.aws_caller_identity.me.account_id}-${var.region}"
}

# 1) El bucket
resource "aws_s3_bucket" "tfstate" {
  bucket = local.state_bucket_name

  lifecycle {
    prevent_destroy = true # Terraform se niega a borrarlo
  }
}

# 2) Versioning: historial de versiones del state
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 3) Cifrado en reposo con llaves administradas por S3 (SSE-S3)
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4) Bloqueo total de acceso público
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}