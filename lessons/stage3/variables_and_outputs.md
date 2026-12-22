# Inputs, locals and outputs

Linh wants the same bookings report for Hanoi, Hue and Da Nang. So far every value in your code is typed in. This page gives a configuration inputs, checked values, shared values and results.

## Variables

A **variable** is an input of your configuration.

```hcl
variable "city" {
  type        = string
  description = "City of the report"
  default     = "Hanoi"
}
```

`type` says what the value may be. Common types are `string`, `number`, `bool`, `list(string)`, `set(string)` and `map(string)`. `description` tells the next person what to put there. `default` is used when nobody gives a value.

You read the value with `var.city`. As a value on its own you write `var.city`, without quotes. Inside a text you write `"Bookings for ${var.city}"`.

A variable without a `default` is required. In a terminal, Terraform stops and asks for it:

```text
var.city
  City of the report

  Enter a value:
```

With `-input=false`, as in scripts and pipelines, it does not ask. It fails:

```text
Error: No value for required variable

  on main.tf line 1:
   1: variable "city" {

The root module input variable "city" is not set, and has no default value.
Use a -var or -var-file command line argument to provide a value for this
variable.
```

## Ways to set a value

![Four places can set the variable city, from weakest to strongest: the default, the environment variable TF_VAR_city, the file terraform.tfvars, and -var on the command line, which wins. An output hands the file name back to terraform output.](../../images/stage3/variables_and_outputs/01_values_in_values_out.png)

From weakest to strongest:

1. `default` in the variable block.
2. The environment variable `TF_VAR_city`.
3. The file `terraform.tfvars`, which Terraform reads by itself.
4. `-var` on the command line.

A file with another name, such as `prod.tfvars`, is read only when you name it with `-var-file=prod.tfvars`. It counts as part of the command line. With several `-var` and `-var-file` options, the last one wins.

A `.tfvars` file holds only names and values:

```hcl
city = "Hue"
```

In a test folder, the default was `Hanoi`, `terraform.tfvars` said `Hue` and `TF_VAR_city` said `Dalat`. These are the lines with `city =` from each plan:

| Command | Result |
|---|---|
| `TF_VAR_city=Dalat terraform plan -var 'city=Da Nang'` | `+ city = "Da Nang"` |
| `TF_VAR_city=Dalat terraform plan` | `+ city = "Hue"` |
| same, after removing `terraform.tfvars` | `+ city = "Dalat"` |
| `terraform plan`, with none of them | `+ city = "Hanoi"` |

## One code, one file of values per environment

An **environment** is a separate copy of your setup, such as dev for trying things and prod for real users. The code stays the same. Only a small file of values differs: `dev.tfvars` and `prod.tfvars`.

```text
terraform plan -var-file=dev.tfvars
terraform plan -var-file=prod.tfvars
```

Be careful. One folder has one state. Here `dev.tfvars` was applied first, then the same folder was planned with `prod.tfvars`:

```text
  # local_file.config must be replaced
-/+ resource "local_file" "config" {
...
      ~ filename             = "out/dev.txt" -> "out/prod.txt" # forces replacement
...
Plan: 1 to add, 0 to change, 1 to destroy.
```

Terraform does not add prod next to dev. It replaces dev with prod. To keep both, each environment needs its own state. A later stage shows how.

## Validation

A **validation** block checks a value before Terraform does anything with it. `condition` must be `true` for good values. `error_message` is what people see when it is `false`.

Two tools for conditions:

- `contains(list, value)` is `true` when the value is in the list.
- `&&` means "and". `var.nights >= 1 && var.nights <= 30` is `true` from 1 to 30.

## Locals

A **local** is a value you build once and use many times. The block is `locals`, with an s. You read it with `local.`, without an s. Nobody can set a local from outside. That is what variables are for.

## Outputs

An **output** is a result that people and scripts can read after an apply.

## Worked example

```hcl
variable "city" {
  type        = string
  description = "City of the report"
  default     = "Hanoi"

  validation {
    condition     = contains(["Hanoi", "Hue", "Da Nang"], var.city)
    error_message = "city must be Hanoi, Hue or Da Nang."
  }
}

locals {
  report_name = "${lower(var.city)}-bookings"
}

resource "local_file" "report" {
  filename = "out/${local.report_name}.txt"
  content  = "Bookings for ${var.city}\n"
}

output "report_file" {
  value = local_file.report.filename
}
```

`lower` makes a text lowercase. First a city that is not in the list:

```text
$ terraform plan -var city=Saigon

Planning failed. Terraform encountered an error while generating this plan.


Error: Invalid value for variable

  on main.tf line 1:
   1: variable "city" {
    ├────────────────
    │ var.city is "Saigon"

city must be Hanoi, Hue or Da Nang.

This was checked by the validation rule at main.tf:6,3-13.
```

Nothing was created. The bad value stopped at the plan. Now a good one:

```text
$ terraform apply -var city=Hue
...
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

report_file = "out/hue-bookings.txt"
```

Read outputs at any time. `-raw` prints only the value, which is what a script wants:

```text
$ terraform output
report_file = "out/hue-bookings.txt"
$ terraform output -raw report_file
out/hue-bookings.txt
```

Now run it again with another city. A value with a space needs quotes:

```text
$ terraform apply -var 'city=Da Nang'
...
      ~ filename             = "out/hue-bookings.txt" -> "out/da nang-bookings.txt" # forces replacement
...
Plan: 1 to add, 0 to change, 1 to destroy.
```

The Hue report is replaced, for the same reason as dev and prod above.

## Secrets

Never put a password in a `.tfvars` file that goes into Git. Everyone who can read the repository can read it, also in old commits.

## Common mistakes

- Quotes around a reference: `"var.city"` is the text `var.city`, not the value.
- `locals.report_name`. Write `local.report_name`.
- A file named `terraform.tfvar`, without the last `s`. Terraform does not read it.
- A range with `>` where you meant `>=`. Then the first allowed value is refused.

Press `n` to move on.
