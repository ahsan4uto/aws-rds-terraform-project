output "bastion_public_ip" {
  description = "SSH into this IP to reach your Bastion host"
  value       = aws_instance.bastion.public_ip
}

output "rds_endpoint" {
  description = "RDS MySQL endpoint (use this to connect from Bastion)"
  value       = aws_db_instance.mysql.endpoint
}

output "rds_port" {
  description = "RDS port"
  value       = aws_db_instance.mysql.port
}

output "s3_bucket_name" {
  description = "S3 bucket for DB backups"
  value       = aws_s3_bucket.db_backups.bucket
}

output "db_password_secret_arn" {
  description = "ARN of the Secrets Manager secret storing DB password"
  value       = aws_secretsmanager_secret.db_password.arn
}

output "ssh_command" {
  description = "Ready-to-use SSH command to connect to Bastion"
  value       = "ssh -i ~/.ssh/id_rsa ec2-user@${aws_instance.bastion.public_ip}"
}

output "mysql_connect_command" {
  description = "Run this INSIDE the Bastion to connect to MySQL"
  value       = "mysql -h ${aws_db_instance.mysql.address} -P 3306 -u ${var.db_username} -p"
}
