# Modules: your own building blocks

An needs a folder for bookings. Tuan needs one for daily revenue. You could copy the same blocks twice. A **module** lets you write them once and use them again.

## Every folder is a module

A **module** is a folder of `.tf` files that is used as one building block. You have written modules since your first exercise. The folder where you run Terraform is the **root module**. A module that another module uses is a **child module**.

```
greet/                  the root module: you run Terraform here
  main.tf
  providers.tf
  modules/
    greeting/           a child module
      main.tf
```

## Calling a module

A `module` block **calls** a child module:

```
module "listings" {
  source = "./modules/dataset"
  name   = "listings"
  owner  = "Hoa"
}
```

- `"listings"` is the label. You choose it. A module block has one label, not two.
- `source` says where the module is. A local path starts with `./` or `../`.
- Every other argument here is a variable of the child module. A variable without a default must be set. A variable with a default may be left out.

One module can be called many times. Each call has its own label, its own values and its own resources.

![The root module calls modules/dataset twice. bookings gets name, owner An and the default layer bronze, and gives back lake/bronze/bookings. daily_revenue gets name, owner Tuan and layer gold, and gives back lake/gold/daily_revenue.](../../images/stage5/modules/01_one_module_used_twice.png)

## Only outputs come out

The root module cannot see inside a child module. It can read the child's outputs, as `module.NAME.OUTPUT`, for example `module.listings.path`.

So the way in is variables, and the way out is outputs.

## Run init again

`terraform init` records where each module is. After you add a new call, Terraform does not know the module yet:

```bash
terraform plan
```

```
Error: Module not installed

  on main.tf line 1:
   1: module "greeting" {

This module is not yet installed. Run "terraform init" to install all modules
required by this configuration.
```

Run `terraform init` after you add a module block, or after you change its `source` or `version`. You do not need it when you only change the values in a call, or edit the files of a local module that is already installed.

## Worked example: greet two people

The module `greeting` has one variable, one file and one output. This is `modules/greeting/main.tf`:

```
variable "person" {
  type = string
}

resource "local_file" "hello" {
  filename = "out/hello_${var.person}.txt"
  content  = "Hello, ${var.person}\n"
}

output "file" {
  value = local_file.hello.filename
}
```

The root `main.tf` calls it with `for_each`. You know `for_each` and `for` from Stage 3. They work on modules too.

```
module "greeting" {
  source   = "./modules/greeting"
  for_each = toset(["hoa", "bao"])

  person = each.key
}

output "files" {
  value = [for g in module.greeting : g.file]
}
```

## Join lines into one text

`join` glues the elements of a list into one text. The first argument goes between the elements. With `""`, nothing goes between them. Try it in `terraform console`:

```
> join("", ["a\n", "b\n"])
<<EOT
a
b

EOT
```

`<<EOT ... EOT` is how Terraform shows a text with several lines. `join` also takes more than one list and glues them all.

## Look at the result

`module.greeting` now holds one object for each key. The `for` expression takes the output `file` from each of them.

```bash
terraform init
```

```
Initializing the backend...

Initializing modules...
- greeting in modules/greeting
...
```

```bash
terraform apply
```

```
...
Plan: 2 to add, 0 to change, 0 to destroy.
...
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

files = [
  "out/hello_bao.txt",
  "out/hello_hoa.txt",
]
```

You cannot reach past the output. An `x.tf` with this output:

```
output "x" {
  value = module.greeting["hoa"].local_file.hello.id
}
```

makes `terraform validate` refuse:

```
Error: Unsupported attribute

  on x.tf line 2, in output "x":
   2:   value = module.greeting["hoa"].local_file.hello.id
    ├────────────────
    │ module.greeting["hoa"] is a object

This object does not have an attribute named "local_file".
```

## Addresses inside a module

```bash
terraform state list
```

```
module.greeting["bao"].local_file.hello
module.greeting["hoa"].local_file.hello
```

The address starts with `module.` and the label of the call. With `for_each`, the key follows. Without `for_each` it is shorter, such as `module.bookings.local_file.readme`.

## Where do file paths start?

Look at the apply above. The module wrote `out/hello_hoa.txt`. That file is in the `out/` folder of the **root** module, not in `modules/greeting/`. A relative path is relative to the folder where you run Terraform.

`path.module` is the folder of the module where you write it. In `modules/greeting` it holds `modules/greeting`. Use it for a file that ships with the module, such as `"${path.module}/template.txt"`.

## Providers in a child module

The root module pins the providers in `providers.tf`. A child module uses them.

A child module needs its own `required_providers` block when it uses a provider that is not from `hashicorp`, such as `kreuzwerker/docker`. Without it, Terraform guesses `hashicorp/docker`, and `terraform init` fails. The `local` and `random` providers are from `hashicorp`, so the modules in this stage need no such block.

## When to write a module

Write a module when you copy the same three resources for the second time. Do not wrap one resource in a module. The caller then writes as much as before, and there is one more folder to read.

## Modules from the registry

Other people publish modules on [registry.terraform.io](https://registry.terraform.io). You call one by its registry address, and you pin the version:

```
module "label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"
}
```

`terraform init` downloads it. A module is code that runs with your rights, so read it before you use it. `version` works only for such sources. With a local path, `terraform init` stops with an error. The exercises use local modules only.

## Moving resources into a module

Your configuration has a resource already, and it is in the state:

```
resource "local_file" "note" {
  filename = "out/note.txt"
  content  = "Ask Hoa\n"
}
```

You move the same block into `modules/note/main.tf` and call it with `module "handover"`. The file does not change, but its address does. It was `local_file.note`. Now it is `module.handover.local_file.note`. After `terraform init`, the plan is bad:

```
  # local_file.note will be destroyed
  # (because local_file.note is not in configuration)
...
  # module.handover.local_file.note will be created
...
Plan: 1 to add, 0 to change, 1 to destroy.
```

For a file this costs little. For a bucket full of data it is a disaster. You know the fix from Stage 2, the `moved` block:

```
moved {
  from = local_file.note
  to   = module.handover.local_file.note
}
```

```bash
terraform plan
```

```
...
  # local_file.note has moved to module.handover.local_file.note
    resource "local_file" "note" {
        id                   = "15b29ec3248212bf82b622e0e0fc7fb020301a92"
        # (10 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
...
```

`terraform apply` then writes the new address into the state. Each resource that moves needs its own `moved` block.

## Your three exercises

1. **Use a module twice.** Call a finished module two times.
2. **Write your own module.** The course opens `modules/table_doc/main.tf`, the file you write. The steps are in `main.tf`, two folders up, in the exercise folder. Read them first.
3. **Move resources into a module.** Use `moved` blocks, and rebuild nothing.

Run every command in the exercise folder, not inside `modules/`.

## Common mistakes

- **`Module not installed`.** You added a module block and did not run `terraform init`.
- **`Unsupported argument`.** The call sets a name that the module has no variable for. Check the spelling in the module's `variable` blocks.
- **`Unsupported attribute` on `module.NAME`.** The module has no output with that name. Only outputs come out.
- **Running Terraform inside `modules/`.** That folder is then treated as a root module of its own. Stay in the exercise folder.
- **Moving code without `moved` blocks.** The plan destroys and creates. Read the last line of the plan before you type `yes`.

Press `n` to move on.
