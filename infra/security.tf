resource "aws_security_group" "alb" {
  name        = "${var.project_prefix}-alb-sg"
  description = "Akses HTTP publik ke Application Load Balancer"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP dari internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound semua tujuan"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-alb-sg"
  }
}

resource "aws_security_group" "ecs" {
  name        = "${var.project_prefix}-ecs-sg"
  description = "Hanya menerima trafik aplikasi dari ALB"
  vpc_id      = aws_vpc.main.id

  # TODO: Tambahkan dua blok ingress agar ECS hanya menerima trafik TCP port 80 dan TCP port 3000
  # dari security_groups = [aws_security_group.alb.id] (tanpa 0.0.0.0/0).

  egress {
    description = "Outbound ke RDS, NAT Gateway, dan AWS API"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-ecs-sg"
  }
}

resource "aws_security_group" "rds" {
  name        = "${var.project_prefix}-rds-sg"
  description = "Hanya menerima koneksi database dari ECS Fargate"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Database port dari ECS"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ecs.id]
  }

  egress {
    description = "Outbound default"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-rds-sg"
  }
}
