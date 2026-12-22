## Hint 1

Each `validation` block goes inside its `variable` block. The condition must be true for good values.

## Hint 2

`contains(list, value)` is true when the value is in the list. For the range, join two comparisons with `&&`. Both 1 and 365 are allowed.

## Hint 3

Inside `variable "environment"`:

```hcl
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
```

The condition inside `variable "retention_days"`, which also needs its own `error_message`:

```hcl
    condition     = var.retention_days >= 1 && var.retention_days <= 365
```
