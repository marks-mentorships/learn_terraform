## Hint 1

`fileset` gives a set of file names, so `each.value` is one name such as `bookings_2020-01.csv`.

## Hint 2

You need that name three times: in `key`, in `source` and in `filemd5(...)`. The last two have `data/` in front of it.

## Hint 3

```hcl
resource "aws_s3_object" "bookings" {
  for_each = fileset("data", "*.csv")

  bucket = aws_s3_bucket.lake.id
  key    = "bronze/bookings/${each.value}"
  source = "data/${each.value}"
  etag   = filemd5("data/${each.value}")
}
```

Then apply, add the line to the March file, and apply again.
