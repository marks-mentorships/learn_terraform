## Hint 1

Both settings are resources of their own. Both start with `bucket = aws_s3_bucket.lake.id`.

## Hint 2

Versioning has a block inside: `versioning_configuration { status = "Enabled" }`. The other resource has four arguments, all `true`.

## Hint 3

```hcl
resource "aws_s3_bucket_versioning" "lake" {
  bucket = aws_s3_bucket.lake.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "lake" {
  bucket = aws_s3_bucket.lake.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```
