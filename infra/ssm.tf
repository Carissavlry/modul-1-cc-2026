resource "aws_ssm_parameter" "db_host" {
  name      = "/${var.project_prefix}/db-host"
  type      = "String"
  value     = aws_db_instance.main.address
  overwrite = true
}

resource "aws_ssm_parameter" "db_port" {
  name      = "/${var.project_prefix}/db-port"
  type      = "String"
  value     = "5432"
  overwrite = true
}

resource "aws_ssm_parameter" "db_name" {
  name      = "/${var.project_prefix}/db-name"
  type      = "String"
  value     = aws_db_instance.main.db_name
  overwrite = true
}

resource "aws_ssm_parameter" "db_user" {
  name      = "/${var.project_prefix}/db-user"
  type      = "String"
  value     = aws_db_instance.main.username
  overwrite = true
}

# TODO: Tambahkan resource "aws_ssm_parameter" "db_password" (Password kira-kira menggunakan tipe SecureString atau String?)

# TODO: Tambahkan resource "aws_ssm_parameter" "s3_bucket"

resource "aws_ssm_parameter" "aws_region" {
  name      = "/${var.project_prefix}/aws-region"
  type      = "String"
  value     = var.aws_region
  overwrite = true
}
