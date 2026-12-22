cat > main.tf <<'E'
locals {
  bucket_arn = "arn:aws:s3:::homestay-lake"
}

data "aws_iam_policy_document" "analysts" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${local.bucket_arn}/gold/*"]
  }
}

resource "aws_iam_policy" "analysts" {
  name   = "homestay-gold-read"
  policy = data.aws_iam_policy_document.analysts.json
}
E
terraform init
terraform apply -auto-approve
