## Hint 1

Do the steps in order: apply first, then `bash drift.sh`. A change by hand shows up as an old value, an arrow and a new value. In a refresh-only plan, the new value is on the right.

## Hint 2

Run `terraform plan -refresh-only` and look for the lines that start with `~`: one in the `tags` of the bucket and one in `versioning_configuration`. Write the two new values into `answers.txt`. Then one normal command repairs both. You do not edit `main.tf`.

## Hint 3

```bash
terraform init
terraform apply
bash drift.sh
terraform plan -refresh-only
```

In `answers.txt`:

```
owner_now = contractor-7
versioning_now = Suspended
```

Then run `terraform apply` again, so that the real bucket matches the code.
