## Hint 1

Start at the last line, `Plan: 2 to add, 1 to change, 2 to destroy`. Then find the resource behind each number. A replacement counts twice: once as add and once as destroy.

## Hint 2

Look at the lines that start with `#`. `must be replaced`, `will be updated in-place` and `will be destroyed` answer three questions. Search for `forces replacement` for the fourth.

## Hint 3

The bucket `aws_s3_bucket.lake` gets a new name, and a bucket cannot be renamed: `bucket` forces the replacement. The logs bucket is changed in place. `aws_s3_object.old_export` is destroyed for good. A replaced bucket is destroyed first. With files in it, the apply fails, or deletes them if `force_destroy` is on. So the plan is not safe.
