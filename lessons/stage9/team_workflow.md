# Review, test, apply

Alone, you read the plan and type `yes`. In a team, someone else must see the change before it happens. This page shows the way from an idea to production.

## The road to production

1. You make a **branch** and change the code.
2. You open a **pull request**.
3. The **plan** goes into the pull request, as a comment or a link.
4. A colleague **reviews** the code and the plan.
5. Someone, or a program, **applies** that plan.

![A conveyor belt with five stations: pull request, checks, plan posted as a comment, a person with a stamp, and apply. A file named tfplan rides the belt from the plan, past the review, to apply.](../../images/stage9/team_workflow/01_the_belt.png)

## The checks in CI

**CI** is a server that runs commands on every pull request. For Terraform it usually runs these, after `terraform init`:

| Command | It stops the change when |
|---|---|
| `terraform fmt -check -recursive` | a file is not formatted |
| `terraform validate` | the configuration is not valid |
| `terraform test` | a test fails |
| `terraform plan -out=release.tfplan` | Terraform cannot make a plan |

`fmt -check` changes nothing. It prints the names of the badly formatted files and ends with an error code.

## A saved plan

A **saved plan** is a plan written to a file. Tuan saves one:

```bash
terraform plan -out=tuan.tfplan
```

```
...
Plan: 2 to add, 0 to change, 0 to destroy.
...
Saved the plan to: tuan.tfplan

To perform exactly these actions, run the following command to apply:
    terraform apply "tuan.tfplan"
```

`terraform show tuan.tfplan` prints the plan again. The reviewer reads this. Then the file is applied:

```bash
terraform apply tuan.tfplan
```

```
local_sensitive_file.env: Creating...
local_file.owners: Creating...
local_file.owners: Creation complete after 0s [id=9cdc1b4abaf3dfb034af8877d63b19b9581332e2]
local_sensitive_file.env: Creation complete after 0s [id=76d6948c4e02f7ff067d437fff013a5b4d70dad5]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

Terraform asks no question. You already decided when you chose the file. It does exactly what the file holds, also if the code has changed since.

A second apply of the same file is refused:

```
Error: Saved plan is stale

The given plan file can no longer be applied because the state was changed by
another operation after the plan was created.
```

A plan is **stale** when the state has changed after the plan was made. The first apply changed the state. Make a new plan and review it again.

Stale is about the state only. If someone changes a real thing by hand after the plan, the state does not change, and Terraform does not refuse the file.

## A plan file can hold secrets

In Tuan's folder, the password is a `sensitive` variable. `terraform show tuan.tfplan` hides it:

```
      + content              = (sensitive value)
```

The file itself still holds it:

```bash
terraform show -json tuan.tfplan | grep -o 'made-up-password' | head -1
```

```
made-up-password
```

Protect a plan file like a password. Do not commit it to Git. Delete it after the apply.

## Read destroy and replace first

A long plan is mostly harmless lines. Start with the last line. If the number "to destroy" is not 0, find every `destroyed` and `must be replaced` line.

```
  # local_file.owners must be replaced
-/+ resource "local_file" "owners" {
      ~ content              = <<-EOT # forces replacement
          - bookings: Bao
          + bookings: An
        EOT
...
Plan: 1 to add, 0 to change, 1 to destroy.
```

`-/+` means destroy, then create. For a text file that is fine. For a database or a bucket full of data, stop and ask.

## terraform test

A **Terraform test** is a file that ends in `.tftest.hcl`, usually in a folder `tests/`. It holds `run` blocks.

- `command = plan` makes a plan only. Nothing is built.
- Without it, a run **applies**. It builds real things and destroys them when the test ends. A test on a folder with local files can overwrite and then delete them.
- `variables` sets the input for this run.
- `assert` has a `condition` that must be true, and an `error_message`.
- `expect_failures` lists what must refuse the input. The run passes only when it does.

Use `assert` for a good value. Use `expect_failures` for a bad one.

## Worked example: test a greeting

This folder holds a small version of the `greeting` module, with a validation added. You run Terraform in it, so here it is the root module. `main.tf`:

```hcl
variable "person" {
  type = string

  validation {
    condition     = var.person != ""
    error_message = "person must not be empty."
  }
}

resource "local_file" "hello" {
  filename = "out/hello_${var.person}.txt"
  content  = "Hello, ${var.person}\n"
}

output "file" {
  value = local_file.hello.filename
}
```

`tests/greeting.tftest.hcl`:

```hcl
run "writes_the_file_for_hoa" {
  command = plan

  variables {
    person = "hoa"
  }

  assert {
    condition     = output.file == "out/hello_hoa.txt"
    error_message = "The file has the wrong path."
  }
}
```

After `terraform init`:

```bash
terraform test
```

```
tests/greeting.tftest.hcl... in progress
  run "writes_the_file_for_hoa"... pass
tests/greeting.tftest.hcl... tearing down
tests/greeting.tftest.hcl... pass

Success! 1 passed, 0 failed.
```

Now break the code: change `hello_` to `hi_` in `filename`, and run the test again.

```
tests/greeting.tftest.hcl... in progress
  run "writes_the_file_for_hoa"... fail

Error: Test assertion failed

  on tests/greeting.tftest.hcl line 9, in run "writes_the_file_for_hoa":
   9:     condition     = output.file == "out/hello_hoa.txt"
    ├────────────────
    │ Diff:
    │ --- actual
    │ +++ expected
    │ - "out/hi_hoa.txt"
    │ + "out/hello_hoa.txt"


The file has the wrong path.
tests/greeting.tftest.hcl... tearing down
tests/greeting.tftest.hcl... fail

Failure! 0 passed, 1 failed.
```

Put `hello_` back. Then add a second run for a bad value:

```hcl
run "refuses_an_empty_name" {
  command = plan

  variables {
    person = ""
  }

  expect_failures = [var.person]
}
```

```
...
  run "writes_the_file_for_hoa"... pass
  run "refuses_an_empty_name"... pass
...
Success! 2 passed, 0 failed.
```

If someone removes the validation, the second run fails with `Missing expected failure`.

## Dev and prod

**Dev** is where you try things. **Prod** is what people use. They run the same code with different values, and each has its **own state**. Two ways to get that:

- **A folder for each.** `dev/` and `prod/` both call the same module.
- **A backend key for each.** One folder, and `terraform init -reconfigure -backend-config="key=prod/terraform.tfstate"` picks the state.

Terraform also has **workspaces**: several states for one configuration and one backend. The folder looks the same in each, so it is easy to apply to the wrong one. This course does not use them.

## Your three exercises

1. **Apply a saved plan.** Plan to a file, read it, apply it, and try to apply it again.
2. **Write a test.** The course opens `tests/naming.tftest.hcl`, but you run the commands one folder up, in the exercise folder.
3. **The final exercise.** Build a small data lake from a list of requirements. It needs Docker and LocalStack, as in Stages 6 to 8.

## Common mistakes

- **A plain `terraform apply` after saving a plan.** It makes a new plan, which nobody reviewed. Give it the file name.
- **A test without `command = plan`.** It builds and destroys real things.
- **An assert that is too weak.** `startswith(output.file, "out/")` still passes when the name is wrong. Compare the whole value.
- **Committing a plan file.** It can hold secrets.

Press `n` to move on.
