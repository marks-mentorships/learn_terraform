# Exercise: Share the state
#
# The state of this lake sits in one file on one laptop. Move it to a bucket.
# 1. Make the bucket for it (Terraform cannot keep its state in a bucket it has yet to make):
#      docker exec tf-localstack awslocal s3 mb s3://homestay-tfstate
# 2. Below, inside a terraform block, write a backend "s3" block:
#      bucket         "homestay-tfstate"
#      key            "lake/terraform.tfstate"
#      region         "us-east-1"
#      use_lockfile   true
# 3. terraform init -backend-config=localstack.hcl
#    Terraform asks if it should copy the state. Type yes.
# 4. terraform state list still works. terraform.tfstate in this folder is empty now.

resource "random_pet" "lake" {
  prefix = "homestay-lake"
  length = 2
}
