## Hint 1

A `run` block has a name in quotes. Inside are `command`, a `variables` block, and what you expect.

## Hint 2

The first run compares with `==` in an `assert` block, which needs a `condition` and an `error_message`. The second run has no assert: `expect_failures` is a list with the variable's address, without quotes.

## Hint 3

```hcl
run "names_the_dev_bucket" {
  command = plan

  variables {
    environment = "dev"
  }

  assert {
    condition     = output.bucket_name == "homestay-lake-dev"
    error_message = "The dev bucket has the wrong name."
  }
}
```

The second run has `environment = "prd"` and `expect_failures = [var.environment]`.
