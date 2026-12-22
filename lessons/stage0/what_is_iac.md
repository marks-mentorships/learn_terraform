# What is infrastructure as code?

## Setting up by hand

Linh founded the homestay booking company in Hanoi. One day she asks how the data lake was made. A **data lake** here is a bucket, which is online storage for files.

Nobody remembers. Somebody clicked it together in a web console in 2019. Which settings did they choose? Can you make a second one for testing? Nobody can say for sure.

## Infrastructure as code

**Infrastructure as code** means that a text file says what must exist, and a program builds it. Terraform is that program.

![Left, by hand: a person clicks Create in a web console, and a bucket with a question mark appears; nobody remembers how it was made in 2019. Right, as code: one main.tf file makes the buckets homestay-dev and homestay-prod with plan and apply.](../../images/stage0/what_is_iac/01_by_hand_or_as_code.png)

A file gives a data team three things:

- It can be **reviewed**. A colleague reads the change before it happens.
- It can be **repeated**. The same file builds a test copy and the real one.
- It can be **put back**. If somebody deletes the bucket, Terraform builds it again. The data inside does not come back.

## Declarative

Terraform is **declarative**: you write the end result, and Terraform works out the steps. You do not write "create a folder, then write a file". You write "this file exists, with this text".

## Four words

- A **provider** is a plugin that teaches Terraform one kind of system, such as local files, Docker or AWS.
- A **resource** is one thing that Terraform creates and manages, such as a file or a bucket.
- A **plan** is the list of changes Terraform would make. Making a plan changes no resource.
- The **state** is the file in which Terraform remembers what it has built.

## A first look

Here is one resource in a file called `main.tf`. You do not need to type it.

```hcl
resource "local_file" "welcome" {
  filename             = "notes/welcome.txt"
  content              = "Bookings data starts here.\n"
  file_permission      = "0644"
  directory_permission = "0755"
}
```

Line by line:

- `resource "local_file" "welcome"`: a resource of type `local_file`. `welcome` is your own name for it.
- `filename`: where the file goes.
- `content`: the text inside. `\n` ends the line.
- `file_permission`: who may read and write the file. `0644` means that you write it and others only read it.
- `directory_permission`: the same for the folder `notes`, if Terraform has to create it.
- `}` closes the block.

The command `terraform plan` shows what Terraform would do. This is part of its real output:

```text
  # local_file.welcome will be created
  + resource "local_file" "welcome" {
...
      + directory_permission = "0755"
      + file_permission      = "0644"
      + filename             = "notes/welcome.txt"
      + id                   = (known after apply)
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

The `+` means "create". Nothing exists yet. The command `terraform apply` would create the file.

## What you will build

You start with files on your own disk. Then you run a Postgres database with Docker. Then you build a data lake on LocalStack, a pretend AWS that runs on your computer. You need no cloud account and you get no bill.

## Terraform and OpenTofu

Since version 1.6, Terraform has the Business Source License. It is not an open source license. **OpenTofu** is an open source copy of Terraform that went its own way. Its language is nearly the same. This course is tested with Terraform only.

## Common mistakes

- Thinking that the file is a script. It does not run from top to bottom.
- Changing a resource by hand after Terraform built it. The file no longer tells the truth.
- Thinking that `terraform plan` creates something. Only `terraform apply` does.

Press `n` to move on.
