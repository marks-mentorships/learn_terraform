# Exercise: Tighten a policy
#
# Someone wrote "*" twice to make an error go away. The loader can now delete the whole lake.
# Its real job: list the bucket, read files under bronze/, write files under silver/.
# 1. Replace the one statement with statements that allow exactly that job:
#      s3:ListBucket on the bucket, s3:GetObject on bronze/, s3:PutObject on silver/
# 2. terraform init, terraform apply

locals {
  bucket_arn = "arn:aws:s3:::homestay-lake"
}

data "aws_iam_policy_document" "loader" {
  statement {
    actions   = ["s3:*"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "loader" {
  name   = "homestay-loader"
  policy = data.aws_iam_policy_document.loader.json
}
