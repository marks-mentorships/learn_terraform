## Hint 1

There are two different rights: seeing the file names, and reading a file. Look at the lesson's table of ARNs. Which one names the bucket, and which one names the files in it?

## Hint 2

Write two `statement` blocks. `actions` and `resources` are both lists. The bucket is `local.bucket_arn`. The gold files are that text with `/gold/*` behind it. Then add an `aws_iam_policy` that takes `data.aws_iam_policy_document.analysts.json`.

## Hint 3

Inside the `data` block:

```hcl
  statement {
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${local.bucket_arn}/gold/*"]
  }
```

Below it:

```hcl
resource "aws_iam_policy" "analysts" {
  name   = "homestay-gold-read"
  policy = data.aws_iam_policy_document.analysts.json
}
```

Then `terraform init` and `terraform apply`.
