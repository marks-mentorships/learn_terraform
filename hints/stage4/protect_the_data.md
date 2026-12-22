## Hint 1

Both rules go in a `lifecycle` block, each inside its own resource. Decide which resource holds the data.

## Hint 2

`prevent_destroy` belongs to the thing that holds the data. `ignore_changes` belongs to the container and takes a list of argument names, without quotes.

## Hint 3

In the volume:

```hcl
  lifecycle {
    prevent_destroy = true
  }
```

In the container:

```hcl
  lifecycle {
    ignore_changes = [labels]
  }
```

Then run `terraform init` and `terraform apply`.
