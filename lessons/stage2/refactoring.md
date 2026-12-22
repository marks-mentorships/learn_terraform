# Change the code, keep the resource

## A new name looks like a new thing

Terraform knows a resource by its address. Change the label in your code and the address changes. Terraform sees one resource that is gone and one that is new.

This resource is applied, with the label `port`:

```hcl
resource "random_integer" "port" {
  min = 8000
  max = 8099
}
```

Change `"port"` to `"warehouse_port"`, then run:

```bash
terraform plan
```

```
...
  # random_integer.port will be destroyed
  # (because random_integer.port is not in configuration)
  - resource "random_integer" "port" {
      - id     = "8028" -> null
...
    }

  # random_integer.warehouse_port will be created
  + resource "random_integer" "warehouse_port" {
      + id     = (known after apply)
...
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

For a random number this only means a new number. For a warehouse it means the old one is deleted with its data, and you get an empty one.

![Top, rename without moved: the box random_integer.port with value 8028 is crossed out, and a new box random_integer.warehouse_port with an unknown value appears. Bottom, with a moved block: a has moved to arrow joins random_integer.port to random_integer.warehouse_port, and both hold the same value 8028.](../../images/stage2/refactoring/01_moved_or_not.png)

## `moved`: same thing, new address

Add this block next to the renamed resource:

```hcl
moved {
  from = random_integer.port
  to   = random_integer.warehouse_port
}
```

`from` is the old address and `to` is the new one. Both are written without quotes. Plan again:

```
...
  # random_integer.port has moved to random_integer.warehouse_port
    resource "random_integer" "warehouse_port" {
        id     = "8028"
        # (3 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

`has moved to`, and nothing to add or destroy. Run `terraform apply` to save the new address in the state. Then:

```bash
terraform state list
```

```
random_integer.warehouse_port
```

## `removed`: stop managing it, keep it

Sometimes another team takes a thing over. Terraform must forget it and leave it where it is.

Deleting the block is not enough. The plan would say `will be destroyed`. Delete the resource block and put a `removed` block in its place:

```hcl
removed {
  from = local_file.notes
  lifecycle {
    destroy = false
  }
}
```

```bash
terraform plan
```

```
...
 # local_file.notes will no longer be managed by Terraform, but will not be destroyed
 # (destroy = false is set in the configuration)
 . resource "local_file" "notes" {
        id                   = "1ca491ae9c8a8d21ccdac51e81afb1fdaf7b5507"
        # (10 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.

Warning: Some objects will no longer be managed by Terraform
...
```

The warning is expected. It tells you what you asked for. After `terraform apply`, the address is gone from `terraform state list` and `out/notes.txt` is still on disk.

`removed` needs Terraform 1.7 or newer.

## The older commands

| Block in code | Older command |
|---|---|
| `moved` | `terraform state mv OLD NEW` |
| `removed` with `destroy = false` | `terraform state rm ADDRESS` |

The commands change the state at once. There is no plan to apply and nothing in your code for a colleague to review. Each has a `-dry-run` option, but the blocks are the better habit.

## When to delete the blocks

A `moved` or `removed` block does its work during an apply. Delete it only when everyone who uses this code has applied it. A colleague with an old state still needs it.

## Common mistakes

- **Applying the rename before you add `moved`.** The old thing is already destroyed. A block cannot bring it back.
- **Writing quotes in `from` or `to`.** An address is not a string.
- **Keeping the resource block next to its `removed` block.** Terraform refuses: the resource is still in the configuration.
- **Skipping the plan.** Read the last line. A rename or a handover should destroy nothing.

Press `n` to move on.
