terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ─────────────────────────────────────────
# KEY PAIR — for SSH into Bastion
# You generate the key locally; Terraform uploads the public key
# ─────────────────────────────────────────
resource "aws_key_pair" "bastion_key" {
  key_name   = "${var.project_name}-bastion-key"
  public_key = file(var.public_key_path)

  tags = {
    Project = var.project_name
  }
}

# ─────────────────────────────────────────
# DATA SOURCE — latest Amazon Linux 2 AMI
# ─────────────────────────────────────────
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ─────────────────────────────────────────
# EC2 BASTION HOST (public subnet)
# Used to SSH in and connect to RDS
# ─────────────────────────────────────────
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.bastion.id]
  key_name               = aws_key_pair.bastion_key.key_name
  iam_instance_profile   = aws_iam_instance_profile.bastion_profile.name

  # Install MySQL client on startup so you can connect to RDS
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y mysql
    yum install -y aws-cli
    echo "Bastion ready!" > /home/ec2-user/ready.txt
  EOF

  tags = {
    Name    = "${var.project_name}-bastion"
    Project = var.project_name
  }
}
