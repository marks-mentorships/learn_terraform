# How Terraform finds the order

## Addresses and attributes

The address of a resource is its type, a dot, and your name: `local_file.listings`. Add one more dot to read an **attribute**, a value that the resource has: `local_file.listings.filename`.

## A reference does two things

A **reference** is an address and an attribute used as a value, without quotes. It:

1. copies the value, and
2. tells Terraform to make the other resource first.

Hoa delivers a file of listings, and next to it a file with its checksum:

```hcl
resource "local_file" "checksum" {
  filename = "lake/listings.sha256"
  content  = "${local_file.listings.content_sha256}  ${local_file.listings.filename}\n"
}

resource "local_file" "listings" {
  filename = "lake/listings.csv"
  content  = "id,city\n2,Hanoi\n"
}

resource "local_file" "note" {
  filename = "lake/note.txt"
  content  = "Delivered by Hoa\n"
}
```

`checksum` refers to `listings`. `note` refers to nothing.

![listings.sha256 refers to listings.csv. On create, listings.csv is number 1 and the checksum file is number 2. On destroy the numbers swap.](../../images/stage1/dependencies/01_order.png)

## The order of the blocks does not matter

`checksum` is written first, but it cannot be made first. Here is the apply:

```bash
terraform apply
```

```
...
local_file.note: Creating...
local_file.listings: Creating...
local_file.note: Creation complete after 0s [id=cec8355718ce79c4bae4d4761935d30272e79012]
local_file.listings: Creation complete after 0s [id=04ee234c2de7ee7b51032a2b5762f5c5a57eb523]
local_file.checksum: Creating...
local_file.checksum: Creation complete after 0s [id=5411ec2bfca1d06a814b54d3e22a987f419c20a1]

Apply complete! Resources: 3 added, 0 changed, 0 destroyed.
```

- `listings` and `note` do not depend on each other, so they start side by side. Their order can differ from run to run.
- `checksum` waits until `listings` is complete.

The plan shows the checksum file's text as `content = (known after apply)`. The text holds a value of a file that does not exist yet.

## terraform graph

`terraform graph` prints the arrows as text:

```bash
terraform graph
```

```
digraph G {
  rankdir = "RL";
  node [shape = rect, fontname = "sans-serif"];
  "local_file.checksum" [label="local_file.checksum"];
  "local_file.listings" [label="local_file.listings"];
  "local_file.note" [label="local_file.note"];
  "local_file.checksum" -> "local_file.listings";
}
```

The last line says: `checksum` depends on `listings`. A tool called Graphviz can draw this text. You do not need it.

## depends_on

Sometimes one thing must come first, but no value shows it. Then you say so:

```hcl
resource "local_file" "done" {
  filename   = "lake/_DONE"
  content    = ""
  depends_on = [local_file.checksum]
}
```

`_DONE` tells readers that the delivery is complete. It copies no value, yet it must be made last. You need `depends_on` rarely. Use a reference whenever there is a value to use.

## terraform destroy

`terraform destroy` removes everything that the folder made. It uses the same arrows, backwards: what was made last goes first. Without `_DONE`, the example destroys like this:

```bash
terraform plan -destroy     # only shows what would go
terraform destroy           # shows it, asks, then does it
```

```
...
Plan: 0 to add, 0 to change, 3 to destroy.

Do you really want to destroy all resources?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes

local_file.note: Destroying... [id=cec8355718ce79c4bae4d4761935d30272e79012]
local_file.checksum: Destroying... [id=5411ec2bfca1d06a814b54d3e22a987f419c20a1]
local_file.note: Destruction complete after 0s
local_file.checksum: Destruction complete after 0s
local_file.listings: Destroying... [id=04ee234c2de7ee7b51032a2b5762f5c5a57eb523]
local_file.listings: Destruction complete after 0s

Destroy complete! Resources: 3 destroyed.
```

`listings` goes only after `checksum` is gone.

## Delete with Terraform, not by hand

Delete `lake/note.txt` with `rm`, and Terraform does not know yet. At the next `plan` it looks at the real file, finds nothing, and wants to make it again:

```
...
  # local_file.note will be created
...
Plan: 1 to add, 0 to change, 0 to destroy.
```

To remove a resource for good, remove it with Terraform: run `destroy`, or delete its block from the code and `apply`.

## Common mistakes

- **Quotes around a reference.** `"local_file.listings.filename"` is just that text. No value is copied and no order is set. Inside a longer text, use `"${...}"`.
- **Expecting the file order to count.** Only references and `depends_on` set the order.
- **Deleting files by hand to clean up.** The code still asks for them, so the next apply brings them back.

Press `n` to move on.
