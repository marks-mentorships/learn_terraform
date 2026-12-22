docker exec tf-localstack awslocal s3 mb s3://homestay-tfstate
cat >> main.tf <<'E'

terraform {
  backend "s3" {
    bucket       = "homestay-tfstate"
    key          = "lake/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
E
terraform init -backend-config=localstack.hcl -migrate-state -force-copy
