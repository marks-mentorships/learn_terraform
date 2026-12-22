## Hint 1

Without help, Terraform sees one resource that is gone and one that is new. A block tells it that both are the same.

## Hint 2

The `moved` block stands on its own, outside the resource. `from` is the old address and `to` is the new one, both without quotes. If you already applied and lost the name, press `x`.

## Hint 3

```hcl
moved {
  from = random_pet.bucket
  to   = random_pet.lake_name
}
```

The resource is now `resource "random_pet" "lake_name"`, and the output uses `random_pet.lake_name.id`.
