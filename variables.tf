variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Used to prefix all resource names"
  type        = string
  default     = "rds-practice"
}

variable "my_ip" {
  description = "Your public IP in CIDR format e.g. 203.0.113.5/32 — find it at https://checkip.amazonaws.com"
  type        = string
}

variable "public_key_path" {
  description = "Path to your SSH public key file e.g. ~/.ssh/id_rsa.pub"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "db_name" {
  description = "Name of the MySQL database to create"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Master username for RDS"
  type        = string
  default     = "admin"
}
