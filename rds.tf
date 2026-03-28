# ─────────────────────────────────────────
# RANDOM PASSWORD for RDS
# ─────────────────────────────────────────
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# ─────────────────────────────────────────
# SECRETS MANAGER — store DB password
# ─────────────────────────────────────────
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.project_name}/rds/password"
  description             = "RDS MySQL master password"
  recovery_window_in_days = 0 # instant delete (for dev/practice)

  tags = {
    Project = var.project_name
  }
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = random_password.db_password.result
}

# ─────────────────────────────────────────
# RDS SUBNET GROUP (requires 2 AZs)
# ─────────────────────────────────────────
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-subnet-group"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]

  tags = {
    Name    = "${var.project_name}-subnet-group"
    Project = var.project_name
  }
}

# ─────────────────────────────────────────
# RDS MySQL Instance (Free Tier)
# ─────────────────────────────────────────
resource "aws_db_instance" "mysql" {
  identifier        = "${var.project_name}-db"
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db_password.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  # Backups
  backup_retention_period = 0        # keep 7 days of automated backups
  backup_window           = "02:00-03:00" # UTC — when backups run

  # Maintenance
  maintenance_window         = "sun:04:00-sun:05:00"
  auto_minor_version_upgrade = true

  # Safety
  skip_final_snapshot       = true  # set false in production!
  deletion_protection       = false # set true in production!
  publicly_accessible       = false # DB stays in private subnet

  tags = {
    Name    = "${var.project_name}-mysql"
    Project = var.project_name
  }
}
