## Hint 1

There are two applies in this exercise: one before you edit, and one after.

## Hint 2

The new column is one more `{ ... },` line inside the square brackets, after `created_at`. If you edited too early, press `x` and start with the apply.

## Hint 3

```bash
terraform init
terraform apply
```

Add this line after the `created_at` line, save, and run `terraform apply` again:

```hcl
    { name = "nights", type = "INTEGER" },
```
