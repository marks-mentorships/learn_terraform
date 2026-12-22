## Hint 1

Import needs two blocks: one that says which real thing, and one that describes it. Run `bash make_bucket.sh` before anything else, or there is nothing to import. Then read the last line of the plan.

## Hint 2

Write an `import` block with `to` and `id`, and a `resource "aws_s3_bucket" "exports"` block. The first plan shows two tags with a minus sign. A minus means that your code does not have them. Add a `tags` map to the resource, then plan again until it says `0 to change`.

## Hint 3

```
import {
  to = aws_s3_bucket.exports
  id = "homestay-legacy-exports"
}

resource "aws_s3_bucket" "exports" {
  bucket = "homestay-legacy-exports"

  tags = {
    team  = "data"
    owner = "Bao"
  }
}
```

Then run `terraform apply`.
