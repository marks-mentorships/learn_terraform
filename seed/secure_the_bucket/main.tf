# Exercise: Make the bucket safe
#
# A bucket's settings are resources of their own. Add two, and refer to aws_s3_bucket.lake.id:
# 1. aws_s3_bucket_versioning.lake: status "Enabled" inside a versioning_configuration block.
#    An overwritten file can then be brought back.
# 2. aws_s3_bucket_public_access_block.lake: set all four switches to true:
#      block_public_acls, block_public_policy, ignore_public_acls, restrict_public_buckets
# 3. terraform init, terraform apply
# 4. docker exec tf-localstack awslocal s3api get-bucket-versioning --bucket homestay-lake-secure

resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-secure"
}
