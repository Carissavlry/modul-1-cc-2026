resource "aws_security_group" "alb-sg" {
  name        = "${var.project_prefix}-alb-sg"
  description = "Akses HTTP publik ke Application Load Balancer"
  vpc_id      = aws_vpc.jalanhalus-vpc.id

  ingress {
    security_group_id = aws_security_group.alb-sg.id
    description       = "HTTP dari internet"
    from_port         = 80
    to_port           = 80
    protocol          = "tcp"
    cidr_blocks       = ["0.0.0.0/0"]
  }

  egress {
    security_group_id = aws_security_group.alb-sg.id
    description       = "Outbound semua tujuan"
    from_port         = 0
    to_port           = 0
    protocol          = "-1"
    cidr_blocks       = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-alb-sg"
  }
}

resource "aws_security_group" "ecs-sg" {
  name        = "${var.project_prefix}-ecs-sg"
  description = "Hanya menerima trafik aplikasi dari ALB"
  vpc_id      = aws_vpc.jalanhalus-vpc.id

  ingress {
    security_group_id            = aws_security_group.ecs-sg.id
    description                  = "HTTP dari internet"
    from_port                    = 80
    to_port                      = 80
    protocol                     = "tcp"
    referenced_security_group_id = [aws_security_group.alb-sg.id]
  }

  ingress {
    security_group_id            = aws_security_group.ecs-sg.id
    description                  = "HTTP dari internet"
    from_port                    = 3000
    to_port                      = 3000
    protocol                     = "tcp"
    referenced_security_group_id = [aws_security_group.alb-sg.id]
  }

  # TODO: Tambahkan dua blok ingress agar ECS hanya menerima trafik TCP port 80 dan TCP port 3000
  # dari security_groups = [aws_security_group.alb.id] (tanpa 0.0.0.0/0).

  egress {
    security_group_id = aws_security_group.ecs-sg.id
    description       = "Outbound ke RDS, NAT Gateway, dan AWS API"
    from_port         = 0
    to_port           = 0
    protocol          = "-1"
    cidr_blocks       = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-ecs-sg"
  }
}

resource "aws_security_group" "rds-sg" {
  name        = "${var.project_prefix}-rds-sg"
  description = "Hanya menerima koneksi database dari ECS Fargate"
  vpc_id      = aws_vpc.jalanhalus-vpc.id

  ingress {
    security_group_id            = aws_security_group.rds-sg.id
    description                  = "Database port dari ECS"
    from_port                    = 5432
    to_port                      = 5432
    protocol                     = "tcp"
    referenced_security_group_id = [aws_security_group.ecs-sg.id]
  }

  egress {
    security_group_id = aws_security_group.rds-sg.id
    description       = "Outbound default"
    from_port         = 0
    to_port           = 0
    protocol          = "-1"
    cidr_blocks       = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_prefix}-rds-sg"
  }
}
