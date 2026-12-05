terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

# Point the AWS provider at Floci. The credentials are dummies.
provider "aws" {
  region     = "us-east-1"
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    rds = "http://localhost:4566"
    ec2 = "http://localhost:4566"
    iam = "http://localhost:4566"
    sts = "http://localhost:4566"
  }
}

variable "db_password" {
  type      = string
  sensitive = true
}

resource "aws_db_instance" "postgres" {
  identifier        = "demo-postgres"
  engine            = "postgres"
  engine_version    = "16"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  db_name  = "appdb"
  username = "postgres"
  password = var.db_password

  # No "port" here on purpose: by default Floci serves RDS on 7001-7099,
  # and setting 5432 would show a change on every plan.

  skip_final_snapshot = true
}

output "db_host" {
  value = aws_db_instance.postgres.address
}

output "db_port" {
  value = aws_db_instance.postgres.port
}
