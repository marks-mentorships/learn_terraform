# Exercise: Start a pretend AWS
#
# 1. In your second tab:
#      source ~/learn_terraform/env.sh
#      docker compose -f ~/learn_terraform/setup/compose.yaml up -d
#      docker compose -f ~/learn_terraform/setup/compose.yaml ps
#    The first start downloads about 450 MB. Read the PORTS column: which port is open?
# 2. The three endpoints below point at the wrong port. Fix them.
# 3. Add an output "account_id" with data.aws_caller_identity.me.account_id.
# 4. terraform init, terraform apply. The account is 000000000000: not a real one.

terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  max_retries                 = 1

  endpoints {
    s3  = "http://localhost:9999"
    iam = "http://localhost:9999"
    sts = "http://localhost:9999"
  }
}

data "aws_caller_identity" "me" {}
