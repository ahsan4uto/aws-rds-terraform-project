# 🗄️ RDS MySQL + S3 Backup — Terraform Practice Project

A complete AWS infrastructure project using Terraform and AWS CLI.

---

## 📁 Project Structure

```
rds-project/
├── main.tf             # Provider, EC2 Bastion, Key Pair
├── vpc.tf              # VPC, Subnets, IGW, Route Tables
├── security_groups.tf  # SG for Bastion and RDS
├── rds.tf              # RDS MySQL, Subnet Group, Secrets Manager
├── s3.tf               # S3 Backup Bucket, Versioning, Lifecycle
├── iam.tf              # IAM Role so EC2 can write to S3
├── variables.tf        # All input variables
├── outputs.tf          # Useful outputs after apply
└── terraform.tfvars    # Your actual values (fill this in!)
```

---

## ✅ STEP 0 — Prerequisites

Make sure you have these installed:

```bash
# Check Terraform
terraform --version   # needs >= 1.3.0

# Check AWS CLI
aws --version

# Configure AWS credentials (run once)
aws configure
# Enter: Access Key, Secret Key, Region (us-east-1), Output format (json)
```

---

## ✅ STEP 1 — Generate SSH Key (if you don't have one)

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
# Press Enter twice (no passphrase for practice)

# Verify files exist
ls ~/.ssh/id_rsa      # private key (NEVER share this)
ls ~/.ssh/id_rsa.pub  # public key (Terraform uploads this to AWS)
```

---

## ✅ STEP 2 — Fill in terraform.tfvars

```bash
# Get your public IP
curl https://checkip.amazonaws.com
# Example output: 203.0.113.5
# Paste it in terraform.tfvars as: my_ip = "203.0.113.5/32"
```

Open `terraform.tfvars` and fill in:
- `my_ip` — your IP from the command above
- Optionally change `aws_region` or `project_name`

---

## ✅ STEP 3 — Initialize Terraform

```bash
cd rds-project/
terraform init
```

Expected output:
```
Initializing provider plugins...
- Installing hashicorp/aws v5.x.x
- Installing hashicorp/random v3.x.x
Terraform has been successfully initialized!
```

---

## ✅ STEP 4 — Plan (dry run, no changes made)

```bash
terraform plan
```

You'll see a list of all resources to be created.
Look for: `Plan: 20+ to add, 0 to change, 0 to destroy`

---

## ✅ STEP 5 — Apply (actually create resources)

```bash
terraform apply
# Type "yes" when prompted
```

⏱️ **RDS takes 5–10 minutes to provision. Be patient!**

When done, you'll see outputs like:
```
bastion_public_ip     = "54.123.45.67"
rds_endpoint          = "rds-practice-db.xxxxx.us-east-1.rds.amazonaws.com:3306"
s3_bucket_name        = "rds-practice-db-backups-a1b2c3d4"
ssh_command           = "ssh -i ~/.ssh/id_rsa ec2-user@54.123.45.67"
mysql_connect_command = "mysql -h rds-practice-db.xxxxx... -P 3306 -u admin -p"
```

---

## ✅ STEP 6 — Verify with AWS CLI

```bash
# Check RDS instance status
aws rds describe-db-instances \
  --query "DBInstances[*].{ID:DBInstanceIdentifier,Status:DBInstanceStatus,Endpoint:Endpoint.Address}" \
  --output table

# Check S3 bucket exists
aws s3 ls | grep rds-practice

# Check EC2 bastion
aws ec2 describe-instances \
  --filters "Name=tag:Project,Values=rds-practice" \
  --query "Reservations[*].Instances[*].{ID:InstanceId,IP:PublicIpAddress,State:State.Name}" \
  --output table

# Retrieve DB password from Secrets Manager
aws secretsmanager get-secret-value \
  --secret-id "rds-practice/rds/password" \
  --query SecretString \
  --output text
```

---

## ✅ STEP 7 — SSH into Bastion and Connect to MySQL

```bash
# 1. SSH into Bastion (copy the ssh_command from terraform output)
ssh -i ~/.ssh/id_rsa ec2-user@<BASTION_PUBLIC_IP>

# 2. Once inside the Bastion, connect to MySQL
#    (copy the mysql_connect_command from terraform output)
mysql -h <RDS_ENDPOINT_ADDRESS> -P 3306 -u admin -p
# Enter the password from Secrets Manager when prompted

# 3. Inside MySQL — try some commands!
SHOW DATABASES;
USE appdb;
CREATE TABLE users (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100), email VARCHAR(100));
INSERT INTO users (name, email) VALUES ('Ali', 'ali@example.com');
SELECT * FROM users;
EXIT;
```

---

## ✅ STEP 8 — Upload a Backup to S3

```bash
# Still inside the Bastion, create a MySQL dump
mysqldump -h <RDS_ENDPOINT_ADDRESS> -u admin -p appdb > /tmp/appdb_backup.sql
# Enter password when prompted

# Upload to S3 (Bastion has IAM role permissions for this)
aws s3 cp /tmp/appdb_backup.sql s3://<S3_BUCKET_NAME>/backups/appdb_backup.sql

# Verify it uploaded
aws s3 ls s3://<S3_BUCKET_NAME>/backups/

# Exit bastion
exit
```

---

## ✅ STEP 9 — Verify S3 backup from your local machine

```bash
# List bucket contents
aws s3 ls s3://<S3_BUCKET_NAME>/backups/

# Download the backup locally to verify
aws s3 cp s3://<S3_BUCKET_NAME>/backups/appdb_backup.sql ./downloaded_backup.sql
cat downloaded_backup.sql
```

---

## ✅ STEP 10 — Destroy Everything (avoid AWS charges!)

```bash
# Always destroy when done practicing!
terraform destroy
# Type "yes" when prompted
```

Verify cleanup:
```bash
aws rds describe-db-instances --output table
aws s3 ls | grep rds-practice
aws ec2 describe-instances --filters "Name=tag:Project,Values=rds-practice" --output table
```

---

## 💰 Estimated Cost

If you leave it running (don't!):
| Resource | Cost |
|---|---|
| RDS db.t3.micro | ~$0.017/hr (~$12/month) |
| EC2 t2.micro | Free tier eligible |
| S3 | ~$0.023/GB/month |
| Secrets Manager | $0.40/secret/month |

**Run `terraform destroy` when done!**

---

## 🧠 What You Learned

- ✅ Multi-file Terraform project structure
- ✅ Custom VPC with public/private subnets
- ✅ Security Groups (least-privilege: DB only accessible from Bastion)
- ✅ RDS MySQL with automated backups
- ✅ Random password generation
- ✅ AWS Secrets Manager for secure credential storage
- ✅ S3 bucket with versioning + lifecycle rules
- ✅ IAM Role attached to EC2 (no hardcoded keys!)
- ✅ Terraform outputs
- ✅ AWS CLI for verification and operations

---

## 🚀 Bonus Challenges

1. Add a **parameter group** to RDS with custom MySQL settings
2. Enable **RDS encryption** at rest (`storage_encrypted = true`)
3. Add a **CloudWatch alarm** for high DB CPU usage
4. Set up **S3 event notifications** when a backup is uploaded
5. Use **Terraform modules** — refactor vpc.tf into a reusable module
