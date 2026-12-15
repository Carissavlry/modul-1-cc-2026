locals {
  photos_bucket_name = "${var.project_prefix}-photos-${var.student_name}-${data.aws_caller_identity.current.account_id}"
}

# Catatan AWS Academy Learner Lab:
# Bucket kosong dibuat terlebih dahulu melalui AWS CLI (step workflow CI/CD) untuk menghindari
# pembatasan SCP s3:GetBucketObjectLockConfiguration pada resource aws_s3_bucket.
# Seluruh konfigurasi keamanan bucket tetap dikelola di bawah ini melalui Terraform.

resource "aws_s3_bucket_public_access_block" "photos" {
  bucket                  = local.photos_bucket_name
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "photos" {
  bucket = local.photos_bucket_name
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "photos" {
  bucket = local.photos_bucket_name
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "photos" {
  bucket     = local.photos_bucket_name
  depends_on = [aws_s3_bucket_versioning.photos]

  rule {
    id     = "tiering-dan-expire"
    status = "Enabled"

    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    expiration {
      days = 365
    }
  }
}
