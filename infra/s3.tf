locals {
  photos_bucket_name = "${var.project_prefix}-photos-${var.student_name}-${data.aws_caller_identity.current.account_id}"
}

# Catatan AWS Academy Learner Lab:
# Bucket kosong dibuat terlebih dahulu melalui AWS CLI (step workflow CI/CD) untuk menghindari
# pembatasan SCP s3:GetBucketObjectLockConfiguration pada resource aws_s3_bucket.
# Seluruh konfigurasi keamanan bucket tetap dikelola di bawah ini melalui Terraform.

# TODO: Lengkapi 4 resource keamanan S3 berikut menggunakan bucket = local.photos_bucket_name:
# 1. resource "aws_s3_bucket_public_access_block" "photos"
#    Aktifkan block_public_acls, block_public_policy, ignore_public_acls, dan restrict_public_buckets
#
# 2. resource "aws_s3_bucket_versioning" "photos"
#    Di dalam blok versioning_configuration, buat supaya Enabled
#
# 3. resource "aws_s3_bucket_server_side_encryption_configuration" "photos"
#    Di dalam rule apply_server_side_encryption_by_default, buat supaya sse_algorithm menggunakan enkripsi AES256
#
# 4. resource "aws_s3_bucket_lifecycle_configuration" "photos" (jangan lupa memakai depends_on)
#    Jalankan setelah resource versioning aktif, lalu tambahkan rule aktif untuk seluruh objek agar berpindah ke kelas Standard-IA setelah 30 hari dan kedaluwarsa setelah 365 hari
