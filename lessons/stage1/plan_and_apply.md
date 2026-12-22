# Write, plan, apply

You write what must exist. Terraform works out the steps. Three commands do the work, and you will use them in every stage of this course.

| Command | What it does | Changes anything? |
|---|---|---|
| `terraform init` | gets the folder ready: links the providers | no resources |
| `terraform plan` | compares your code with what exists, and lists the differences | no |
| `terraform apply` | shows the plan again, asks, then carries it out | yes, after you type `yes` |

![Three boxes. Your code and the state, plus the real world, go into terraform plan, which lists changes with the symbols + ~ - and -/+. terraform apply carries the list out on the real world.](../../images/stage1/plan_and_apply/01_plan_then_apply.png)

The **state** is Terraform's record of what it made. It lives in the file `terraform.tfstate`. Stage 2 is all about it.

## terraform init

Run `init` once in each folder, before anything else. Here is a folder with `providers.tf`, `.terraform.lock.hcl` and this `main.tf`:

```hcl
resource "local_file" "hello" {
  filename = "lake/hello.txt"
  content  = "Hello from Linh\n"
}
```

```bash
terraform init
```

```
Initializing the backend...

Initializing provider plugins...
- Reusing previous version of hashicorp/local from the dependency lock file
- Reusing previous version of hashicorp/random from the dependency lock file
- Using hashicorp/local v2.9.1 from the shared cache directory
- Using hashicorp/random v3.9.1 from the shared cache directory

Terraform has been successfully initialized!
...
```

`.terraform.lock.hcl` is the **lock file**. It records the exact provider versions. The folders of this course already have one, so `init` reuses it. In a new folder without one, `init` writes it.

## terraform plan

`plan` compares the code with what exists. It changes nothing, so you can run it as often as you like.

```bash
terraform plan
```

```
Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # local_file.hello will be created
  + resource "local_file" "hello" {
      + content              = <<-EOT
            Hello from Linh
        EOT
...
      + filename             = "lake/hello.txt"
      + id                   = (known after apply)
    }

Plan: 1 to add, 0 to change, 0 to destroy.
...
```

- `local_file.hello` is the **address** of the resource: its type, a dot, then your name for it.
- `+` means create.
- `(known after apply)` is a value that does not exist yet. The `id` appears only when the file has been made.
- `<<-EOT ... EOT` is how Terraform shows a text that ends with a line break.

## terraform apply

`apply` shows the same plan, then waits. Only the full word `yes` starts the work. Anything else cancels.

```bash
terraform apply
```

```
...
Plan: 1 to add, 0 to change, 0 to destroy.

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

local_file.hello: Creating...
local_file.hello: Creation complete after 1s [id=c702276bd7030d7154adb17df01c6105e7a701ac]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

Run `plan` again. The code and the file now agree:

```
local_file.hello: Refreshing state... [id=c702276bd7030d7154adb17df01c6105e7a701ac]

No changes. Your infrastructure matches the configuration.
...
```

## The symbols

| Symbol | Meaning |
|---|---|
| `+` | create |
| `~` | update in place: the thing stays, something on it changes |
| `-` | destroy |
| `-/+` | destroy, then create a new one (a **replacement**) |

Read the last line of a plan first: `Plan: 1 to add, 0 to change, 0 to destroy.` A replacement counts twice, as one add and one destroy.

## A change that replaces

Change `Linh` to `Tuan` in `main.tf`, save, and plan:

```bash
terraform plan
```

```
...
  # local_file.hello must be replaced
-/+ resource "local_file" "hello" {
      ~ content              = <<-EOT # forces replacement
          - Hello from Linh
          + Hello from Tuan
        EOT
...
      ~ id                   = "c702276bd7030d7154adb17df01c6105e7a701ac" -> (known after apply)
        # (3 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
...
```

Two places tell you what happens to the resource: the `#` line above it (`must be replaced`) and the symbol in front of the word `resource` (`-/+`). The `~` inside the block only marks the arguments that get a new value.

`# forces replacement` marks the argument that cannot be changed in place. A `local_file` is always replaced. Other resources differ. An S3 bucket (Stage 6) can change its tags in place, but it cannot be renamed. A new name means a new, empty bucket, and the old one must be destroyed. If it still holds files that Terraform does not manage, the apply stops with the error `BucketNotEmpty`. With the setting `force_destroy = true`, those files are deleted with the bucket.

## Common mistakes

- **Running `plan` or `apply` before `init`.** Terraform stops with an error. Run `terraform init` in that folder.
- **Typing `y` at the question.** Only `yes` is accepted. With anything else, Terraform says `Apply cancelled.`
- **Reading only the last line.** `1 to add, 1 to destroy` can be one replacement or two separate resources. Read the `#` lines.
- **Being in the wrong folder.** Terraform reads the `.tf` files of the folder you are in.

Press `n` to move on.
