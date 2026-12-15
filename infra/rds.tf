resource "aws_db_subnet_group" "db-subnet" {
  name       = "${var.project_prefix}-db-subnet-group"
  subnet_ids = [aws_subnet.jalanhalus-private-subnet-1a.id, aws_subnet.jalanhalus-private-subnet-1b.id]

  tags = {
    Name = "${var.project_prefix}-db-subnet-group"
  }
}

resource "aws_db_instance" "db" {
  identifier              = "jalanhalus-db"
  allocated_storage       = 10
  db_name                 = "mydb"
  engine                  = "postgres"
  engine_version          = "16"
  instance_class          = "db.t3.micro"
  username                = "jhadmin"
  password                = var.db_password
  publicly_accessible     = false
  multi_az                = false
  skip_final_snapshot     = true
  deletion_protection     = false
  backup_retention_period = 0

  tags = {
    Name = "${var.project_prefix}-db"
  }
}

# TODO: Lengkapi resource "aws_db_instance" "main" sesuai spesifikasi pada modul soal:
# - identifier              = "${var.project_prefix}-db"
# - engine                  = "postgres", engine_version = "16"
# - instance_class          = "db.t3.micro"
# - allocated_storage       = 20, storage_type = "gp3", storage_encrypted = true
# - db_name                 = "jalanhalusdb", username = "jhadmin", password = (panggil dari variabel db_password)
# - db_subnet_group_name    = aws_db_subnet_group.main.name
# - vpc_security_group_ids  = [aws_security_group.rds.id]
# - publicly_accessible     = false, multi_az = false, skip_final_snapshot = true, deletion_protection = false, backup_retention_period = 0
# - tags                    = { Name = "${var.project_prefix}-db" }
