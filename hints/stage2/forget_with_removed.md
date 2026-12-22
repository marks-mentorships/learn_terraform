## Hint 1

If you only delete the block, Terraform deletes the file. A `removed` block says what should happen instead.

## Hint 2

`from` is the address `local_file.campaigns`, without quotes. The resource block and the `removed` block cannot both be there. If the file is already gone, press `x`.

## Hint 3

```hcl
removed {
  from = local_file.campaigns
  lifecycle {
    destroy = false
  }
}
```

Put it in place of the block `resource "local_file" "campaigns"`, then plan and apply.
