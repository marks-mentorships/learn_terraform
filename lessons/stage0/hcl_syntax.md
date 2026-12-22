# Reading and writing HCL

Terraform files end in `.tf`. Their language is called **HCL**.

## Blocks

A **block** has a type, some labels and a body between `{` and `}`.

![The block resource local_file readme with four labels: resource is the block type, local_file is the resource type, readme is your own name, and filename = lake/README.md is an argument. The last two labels join into the address local_file.readme.](../../images/stage0/hcl_syntax/01_parts_of_a_block.png)

In a `resource` block, the first label is the **resource type**. The provider decides which types exist. The second label is **your name** for this resource. Together they make its **address**: `local_file.readme`.

## Arguments

An **argument** is `name = value`, inside a block.

```hcl
owner  = "data-team"           # text: double quotes
length = 2                     # number: no quotes
public = false                 # true or false: no quotes
layers = ["bronze", "silver"]  # list: square brackets
tags   = { team = "data" }     # map: curly brackets
```

`#` starts a comment. Terraform does not read the rest of that line.

## References

A **local value** is a name for a value. You define it in a `locals` block and use it as `local.<name>`.

```hcl
locals {
  owner = "data-team"
}
```

A **reference** points at a value somewhere else. It has no quotes: `local.owner`. To put it inside a text, use `${ }`: `"Owner: ${local.owner}"`.

With quotes only, `"local.owner"` is just the eleven characters `local.owner`.

## Longer text

For text with several lines, use a **heredoc**. It starts with `<<-EOT` and ends with `EOT` on its own line. `<<-` also removes the indent that all lines share.

```hcl
content = <<-EOT
  # Homestay data lake
  Owner: ${local.owner}
EOT
```

## Files and order

Terraform reads all `.tf` files of one folder as one. The file names do not matter. The order of the blocks does not matter.

## Check your file

`terraform validate` looks for mistakes. Run `terraform init` in the folder first, because `validate` needs the providers. This file has one mistake:

```hcl
locals {
  owner = "data-team"
}

resource "random_pets" "lake" {
  prefix    = local.owner
  length    = 2
  separator = "-"
  keepers = {
    env = "dev"
  }
}
```

```bash
terraform validate
```

```text

Error: Invalid resource type

  on main.tf line 5, in resource "random_pets" "lake":
   5: resource "random_pets" "lake" {

The provider hashicorp/random does not support resource type "random_pets".
Did you mean "random_pet"?
```

Read the file name and the line number first. Then read the last two lines. Change `random_pets` to `random_pet` and run it again:

```text
Success! The configuration is valid.
```

`terraform fmt` does a different job. It fixes the layout, such as the spaces that line up the `=` signs. It prints the names of the files it changed. It does not find wrong names.

Terraform may stop at the first kind of mistake. Fix what it names and run the command again. The same message can also appear more than once.

## Common mistakes

- Quotes around a reference. Terraform then takes it as plain text.
- No quotes around text. Terraform then takes `data-team` as a reference and reports an error.
- `local` and `locals` mixed up. The block is `locals`. The reference is `local.<name>`.

Press `n` to move on.
