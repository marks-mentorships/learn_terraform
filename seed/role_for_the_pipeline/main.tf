# Exercise: A role for the pipeline
#
# The policy is ready. Nobody can use it yet.
# 1. Complete the trust document: one statement with action "sts:AssumeRole" and a
#    principals block: type "Service", identifiers ["glue.amazonaws.com"].
#    It says who may take the role.
# 2. Write aws_iam_role.pipeline: name "homestay-pipeline",
#    assume_role_policy = the json of the trust document.
# 3. Write aws_iam_role_policy_attachment.pipeline: the role's name and the policy's arn.
# 4. terraform init, terraform apply

resource "aws_iam_policy" "write_silver" {
  name = "homestay-pipeline-write"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = ["arn:aws:s3:::homestay-lake/silver/*"]
    }]
  })
}

data "aws_iam_policy_document" "trust" {
  # TODO: one statement block
}
