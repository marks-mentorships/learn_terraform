## Hint 1

All three answers come from two commands: `terraform state list` and `terraform state show`.

## Hint 2

A resource with `for_each` has one line for each copy, and every line counts. For the port, look at the attribute `result`.

## Hint 3

```bash
terraform init
terraform state list
terraform state show random_pet.lake
terraform state show random_integer.warehouse_port
```

Count the lines of the list. Copy `id` from the first show and `result` from the second, without quotes.
