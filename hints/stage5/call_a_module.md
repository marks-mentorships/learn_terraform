## Hint 1

A module call looks like a resource with one label. It always needs `source`. Read the `variable` and `output` blocks in `modules/dataset/main.tf`.

## Hint 2

The arguments have the names of the module's variables. `layer` has a default, so the first call leaves it out. An output of a module is `module.NAME.OUTPUT`.

## Hint 3

```
module "bookings" {
  source = "./modules/dataset"
  name   = "bookings"
  owner  = "An"
}

output "paths" {
  value = [module.bookings.path, module.daily_revenue.path]
}
```

Write the second module, `daily_revenue`, the same way, with `owner = "Tuan"` and `layer = "gold"`. Then run `terraform init` again and `terraform apply`.
