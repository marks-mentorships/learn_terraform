## Hint 1

Write the job down first, in plain words: what does the loader do, and where? Each of those is one action on one place. Nothing else belongs in the policy.

## Hint 2

Use three `statement` blocks. If two actions share a statement, each of them works on every resource of that statement: reading `silver/` or writing `bronze/` would then be allowed too. Listing needs the bucket ARN. Reading and writing need object ARNs.

## Hint 3

Replace the old statement with these:

```hcl
  statement {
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
```

Then `terraform init` and `terraform apply`.
