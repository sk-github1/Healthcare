provider "aws" { region = var.region }
resource "random_id" "id" { byte_length = 4 }

# KMS key
resource "aws_kms_key" "s3_key" {
  description = "KMS key for encrypting medical reports"
}

# S3 reports bucket (private + KMS)
resource "aws_s3_bucket" "reports" {
  bucket = "med-reports-${random_id.id.hex}"
  acl    = "private"
  versioning { enabled = true }
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default { 
        sse_algorithm = "aws:kms"
        kms_master_key_id = aws_kms_key.s3_key.arn
      }
    }
  }
}
resource "aws_s3_bucket_public_access_block" "reports_block" {
  bucket = aws_s3_bucket.reports.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Minimal VPC module placeholder (replace with your module)
module "vpc" {
  source = "terraform-aws-modules/vpc/aws"
  name = "med-vpc-${random_id.id.hex}"
  cidr = "10.0.0.0/16"
  azs = ["${var.region}a", "${var.region}b"]
  public_subnets = ["10.0.1.0/24"]
  private_subnets = ["10.0.2.0/24"]
}

# Security group for connector
resource "aws_security_group" "connector_sg" {
  name   = "connector-sg-${random_id.id.hex}"
  vpc_id = module.vpc.vpc_id
  ingress { from_port = 8080; to_port = 8080; protocol = "tcp"; cidr_blocks = ["0.0.0.0/0"] }
  egress  { from_port = 0; to_port = 0; protocol = "-1"; cidr_blocks = ["0.0.0.0/0"] }
}

# EC2 instance for Mirth/Connector
data "aws_ami" "al2" {
  most_recent = true
  filter { name = "name"; values = ["amzn2-ami-hvm-*-x86_64-ebs"] }
  owners = ["amazon"]
}

resource "aws_iam_role" "ec2_role" {
  name = "ec2-mirth-role-${random_id.id.hex}"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

data "aws_iam_policy_document" "ec2_assume" {
  statement { principals { type = "Service"; identifiers = ["ec2.amazonaws.com"] } actions = ["sts:AssumeRole"] }
}

resource "aws_iam_role_policy" "ec2_policy_attach" {
  name = "ec2-mirth-policy-${random_id.id.hex}"
  role = aws_iam_role.ec2_role.id
  policy = file("../iam/ec2_policy.json")
}

resource "aws_instance" "connector" {
  ami           = data.aws_ami.al2.id
  instance_type = var.instance_type
  subnet_id     = module.vpc.public_subnets[0]
  vpc_security_group_ids = [aws_security_group.connector_sg.id]
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  user_data = file("../scripts/install_mirth.sh")
  tags = { Name = "mirth-connector" }
}

resource "aws_iam_instance_profile" "ec2_profile" { name = "ec2-mirth-profile-${random_id.id.hex}"; role = aws_iam_role.ec2_role.name }

# RDS (placeholder) - use modules for production
resource "aws_db_instance" "fhir" {
  engine            = "postgres"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  name              = "fhirdb"
  username          = var.db_user
  password          = var.db_password
  skip_final_snapshot = true
  publicly_accessible = false
}
