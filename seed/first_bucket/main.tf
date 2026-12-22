# Exercise: Your first bucket
#
# providers.tf already points at LocalStack.
# 1. Write aws_s3_bucket.lake:
#      bucket   "homestay-lake-dev"
#      tags     team = "data", environment = "dev"
# 2. Add an output "bucket_arn" with the bucket's arn.
# 3. terraform init, terraform apply
# 4. Ask LocalStack itself:  docker exec tf-localstack awslocal s3 ls

