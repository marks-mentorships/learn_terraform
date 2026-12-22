## Hint 1

You have written every part before. Look at your own files in `playground/`: `secure_the_bucket`, `upload_the_data`, `read_only_policy`, `role_for_the_pipeline` and `validate_a_variable`.

## Hint 2

Start with the variable and a local value `name = "homestay-final-${var.environment}"`. Then work from top to bottom and run `terraform plan` after each part. Use `aws_s3_bucket.lake.arn` in the policy instead of a typed-in arn.

## Hint 3

The parts that people miss:

- `terraform.tfvars` holds `environment = "prod"`
- the policy has two statements: `s3:ListBucket` on the bucket arn, `s3:GetObject` on `"${aws_s3_bucket.lake.arn}/bronze/*"`
- `for_each = fileset("data", "*.csv")` with an `etag`
- the role is named `local.name` and the policy `"${local.name}-read"`
- run `terraform fmt` at the end

A full solution is in `tests/solutions/final_lake.sh`.
