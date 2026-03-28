# ─────────────────────────────────────────
# S3 BUCKET — for DB backups/exports
# ─────────────────────────────────────────
resource "aws_s3_bucket" "db_backups" {
  bucket        = "${var.project_name}-db-backups-${random_id.bucket_suffix.hex}"
  force_destroy = true # allows terraform destroy to delete even if bucket has files

  tags = {
    Name    = "${var.project_name}-db-backups"
    Project = var.project_name
  }
}

# Random suffix so bucket name is globally unique
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# Block all public access — backups should never be public
resource "aws_s3_bucket_public_access_block" "db_backups" {
  bucket = aws_s3_bucket.db_backups.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable versioning — keeps older backup versions safe
resource "aws_s3_bucket_versioning" "db_backups" {
  bucket = aws_s3_bucket.db_backups.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Lifecycle rule — auto-delete backups older than 30 days
resource "aws_s3_bucket_lifecycle_configuration" "db_backups" {
  bucket = aws_s3_bucket.db_backups.id

  rule {
    id     = "expire-old-backups"
    status = "Enabled"

    filter {
      prefix = "backups/"
    }

    expiration {
      days = 30
    }

    noncurrent_version_expiration {
      noncurrent_days = 7
    }
  }
}
