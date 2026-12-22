## Hint 1

Read the plan backwards: what Terraform wants to remove is what your code does not have yet. Do not apply that plan.

## Hint 2

Copy the name and the value of the tag from the line with the minus sign into the `tags` map in `main.tf`. Plan again until it says `No changes`, then run `terraform apply -refresh-only`. If you removed the tag by mistake, run `bash finance.sh` again.

## Hint 3

```
  tags = {
    team        = "data"
    cost_center = "FIN-42"
  }
```

`terraform plan` now says `No changes`. Finish with `terraform apply -refresh-only` and type `yes`.
