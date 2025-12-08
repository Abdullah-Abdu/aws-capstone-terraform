# Create subnet group for Aurora Cluster
resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-subnet-group"
  subnet_ids = [aws_subnet.private_subnet_1.id, aws_subnet.private_subnet_2.id]
}

resource "aws_db_instance" "mysql" {
  allocated_storage      = "20"
  storage_type           = "gp2"
  db_name                = var.db_name1
  engine                 = "mariadb"
  engine_version         = "10.11.15"
  instance_class         = "db.t3.micro"
  identifier             = "rds-db-terraform"
  username               = var.db_username1
  password               = var.db_password1
  skip_final_snapshot    = true
  multi_az               = true
  storage_encrypted      = false
  publicly_accessible    = false
  vpc_security_group_ids = [aws_security_group.aws_rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name

  tags = {
    Name = "rds_db_wordpress"
  }
}

# Output the endpoint
output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}