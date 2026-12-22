## Hint 1

You know the `moved` block from Stage 2. Only the new address is different. Run `terraform state list` to see the old addresses.

## Hint 2

The new addresses are `module.lake.random_pet.name` and `module.lake.local_file.readme`. If the plan wants to create something, one of the two blocks is missing.

## Hint 3

```
module "lake" {
  source  = "./modules/lake"
  company = "homestay"
}

moved {
  from = random_pet.name
  to   = module.lake.random_pet.name
}

moved {
  from = local_file.readme
  to   = module.lake.local_file.readme
}
```

Delete both `resource` blocks. The output value is `module.lake.bucket_name`. Run `terraform init`, then `terraform plan`.
