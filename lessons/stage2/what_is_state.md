# What the state is for

## One line between your code and a real thing

Your code has an **address** for each resource, such as `local_file.todo`. The real thing has an **id**. Terraform writes both down in the **state**, a file in the folder called `terraform.tfstate`.

![Three columns. Code: resource local_file.todo in main.tf. State: the address local_file.todo tied to the id c6f32a79... in terraform.tfstate. Real world: the file out/todo.txt on disk.](../../images/stage2/what_is_state/01_state_ties.png)

## Why Terraform needs it

The code says what must exist. It does not say what Terraform already made. Without the state:

- Terraform would not know that a file on disk is its own.
- You delete a block from your code. Terraform could not find what to delete.

Here is a folder that was applied before. Its state file was moved away, and then:

```bash
terraform plan
```

```
...
  # local_file.note["a"] will be created
  # local_file.note["b"] will be created
  # random_password.api will be created
  # random_pet.team will be created
...
Plan: 4 to add, 0 to change, 0 to destroy.
```

All four exist already. Terraform does not remember them, so it wants to make them again.

## The small project for this page

```hcl
resource "random_pet" "team" {
  prefix = "tuan"
  length = 2
}

resource "random_password" "api" {
  length  = 12
  special = false
}

resource "local_file" "note" {
  for_each = toset(["a", "b"])

  filename = "out/${each.key}.txt"
  content  = "Note ${each.key} from ${random_pet.team.id}\n"
}

output "api_password" {
  value     = random_password.api.result
  sensitive = true
}
```

Two things here are new. `for_each` makes one copy of `local_file.note` for `"a"` and one for `"b"`. Stage 3 teaches it. An **output** is a value that Terraform shows after an apply.

## Look inside, safely

List every address in the state:

```bash
terraform state list
```

```
local_file.note["a"]
local_file.note["b"]
random_password.api
random_pet.team
```

Each copy made by `for_each` has its own line and its own key in `[ ]`.

Show one resource:

```bash
terraform state show random_pet.team
```

```
# random_pet.team:
resource "random_pet" "team" {
    id        = "tuan-mint-fox"
    length    = 2
    prefix    = "tuan"
    separator = "-"
}
```

The lines are the **attributes**: the values Terraform knows about this resource. An address with `[ ]` needs single quotes, so that the shell leaves it alone:

```bash
terraform state show 'local_file.note["a"]'
```

`terraform show`, with nothing after it, prints every resource and output in the state. None of these three commands changes anything.

## The file itself

`terraform.tfstate` is JSON, a plain text format. This is its start:

```
{
  "version": 4,
  "terraform_version": "1.16.1",
  "serial": 5,
  "lineage": "39e834d0-9b6f-32da-f254-13bab4907b91",
  "outputs": {
...
```

**Read it, never edit it.** One wrong character and Terraform cannot use it.

`serial` goes up when the state changes. When an apply changes the state, the old version is saved as `terraform.tfstate.backup`. After one more apply that changed the two notes:

```bash
grep serial terraform.tfstate terraform.tfstate.backup
```

```
terraform.tfstate:  "serial": 10,
terraform.tfstate.backup:  "serial": 5,
```

The backup holds the state from before the last change. It is one step back, not a history.

## Secrets

An output that holds a secret must say `sensitive = true`. Without that line, `terraform plan` stops with `Output refers to sensitive values`.

With it, the screen hides the value:

```bash
terraform state show random_password.api
```

```
# random_password.api:
resource "random_password" "api" {
...
    result      = (sensitive value)
...
}
```

The file does not:

```bash
grep '"result"' terraform.tfstate
```

```
            "result": "KWx5Z0qOyb8X",
                "value": "result"
```

The first line is the password, as plain text. (The second line is Terraform's note that `result` is sensitive.) `terraform output -raw api_password` prints it too.

`sensitive = true` hides a value on the screen. It does not encrypt it. Whoever can read the state can read your secrets.

## State and Git

So never commit the state. Put these two lines in `.gitignore`:

```
*.tfstate*
.terraform/
```

| File | In Git? | Why |
|---|---|---|
| `terraform.tfstate`, `terraform.tfstate.backup` | No | can hold secrets |
| `.terraform/` | No | downloaded providers, `terraform init` makes it again |
| `.terraform.lock.hcl` | Yes | everyone gets the same provider versions |
| `*.tf` | Yes | your code |

A team still has to share the state. Stage 8 shows how.

## Common mistakes

- **Leaving out the quotes** in `terraform state show local_file.note["a"]`. Put single quotes around the address. Without them you see:
  - **Mac:** `no matches found: local_file.note[a]`
  - **WSL:** `Error: Error parsing instance address: local_file.note[a]`
- **Editing `terraform.tfstate` by hand.** Change the code and apply instead.
- **Thinking `sensitive = true` protects the file.** It only hides the screen output.
- **Ignoring `.terraform.lock.hcl` in Git.** Commit it.

Press `n` to move on.
