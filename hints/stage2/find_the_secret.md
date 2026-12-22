## Hint 1

Read the end of the error of `terraform plan`. It shows the missing line.

## Hint 2

After the apply, open `terraform.tfstate` in your editor and search for `"result"`. The password is the 20 characters after it.

## Hint 3

```hcl
output "warehouse_password" {
  value     = random_password.warehouse.result
  sensitive = true
}
```

Then `terraform apply`, and `grep '"result"' terraform.tfstate`. Copy the text between the quotes into `answers.txt`.
