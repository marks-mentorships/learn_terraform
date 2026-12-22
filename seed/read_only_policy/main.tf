# Exercise: Let analysts read, and nothing more
#
# 1. Complete the policy document with two statements:
#      list the bucket     action "s3:ListBucket"   resource: the bucket itself
#      read the gold files  action "s3:GetObject"   resource: everything under gold/
#    Listing is a right on the bucket. Reading is a right on the objects.
# 2. Write aws_iam_policy.analysts: name "homestay-gold-read",
#    policy = the json of the document.
# 3. terraform init, terraform apply
# LocalStack stores policies, but its free version does not enforce them. Read yours with care.

locals {
  bucket_arn = "arn:aws:s3:::homestay-lake"
}

data "aws_iam_policy_document" "analysts" {
  # TODO: two statement blocks
}
