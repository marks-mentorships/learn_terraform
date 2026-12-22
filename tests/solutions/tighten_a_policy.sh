python3 - <<'E'
p = "main.tf"
s = open(p).read()
s = s.replace('''  statement {
    actions   = ["s3:*"]
    resources = ["*"]
  }
''', '''  statement {
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${local.bucket_arn}/bronze/*"]
  }

  statement {
    actions   = ["s3:PutObject"]
    resources = ["${local.bucket_arn}/silver/*"]
  }
''')
open(p, "w").write(s)
E
terraform init
terraform apply -auto-approve
