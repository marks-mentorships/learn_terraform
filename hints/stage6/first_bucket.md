## Hint 1

The resource type is in the task: `aws_s3_bucket`. Tags are one argument that holds a map.

## Hint 2

A map is written with braces and an equals sign: `tags = { ... }`. The arn is an attribute that AWS gives back.

## Hint 3

```hcl
resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-dev"

  tags = {
    team        = "data"
    environment = "dev"
  }
}

output "bucket_arn" {
  value = aws_s3_bucket.lake.arn
}
```
