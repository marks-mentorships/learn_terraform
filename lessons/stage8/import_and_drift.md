# When reality and code disagree

Terraform knows three things: your code, the state, and the real world. They do not always agree. Bao made a bucket by hand in 2019. Hoa changed a tag in the web console on a busy evening. This page shows what to do about both.

## Three situations

| Situation | What the plan says | What you do |
| --- | --- | --- |
| In the code, but not real | it will be created | apply |
| Real, but not in the code | nothing at all | import it |
| Both, but different | it will be updated | decide who is right |

The second row is the dangerous one. A plan never mentions a thing that Terraform does not know.

## Import: adopt what exists

To **import** is to put an existing thing into the state, so that Terraform manages it from now on. It needs two blocks:

```
import {
  to = aws_s3_bucket.reports
  id = "homestay-lesson8-reports"
}

resource "aws_s3_bucket" "reports" {
  bucket = "homestay-lesson8-reports"
}
```

- `import` says which real thing. `to` is the address in your code. `id` is the name that the provider uses. For an S3 bucket, it is the bucket name.
- `resource` says how the thing should be.

This bucket already has two tags, `team = data` and `purpose = reports`. The resource block has none, so the plan wants to remove them:

```
...
  # aws_s3_bucket.reports will be updated in-place
  # (imported from "homestay-lesson8-reports")
  ~ resource "aws_s3_bucket" "reports" {
...
      ~ tags                        = {
          - "purpose" = "reports" -> null
          - "team"    = "data" -> null
        }
...
Plan: 1 to import, 0 to add, 1 to change, 0 to destroy.
```

`1 to change` means: the code does not describe the real bucket yet. Do not apply. Add the tags to the resource and plan again:

```
  tags = {
    team    = "data"
    purpose = "reports"
  }
```

```
...
Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.
```

Now apply:

```
...
aws_s3_bucket.reports: Importing... [id=homestay-lesson8-reports]
aws_s3_bucket.reports: Import complete [id=homestay-lesson8-reports]

Apply complete! Resources: 1 imported, 0 added, 0 changed, 0 destroyed.
```

The next plan says `No changes`. The import block has done its job, and you may delete it.

## Can Terraform write the resource?

With only an import block, `terraform plan -generate-config-out=generated.tf` writes a resource for you. The feature is experimental, and the result needs editing. For this bucket, it wrote arguments that Terraform then refused:

```
Error: Value for unconfigurable attribute

  with aws_s3_bucket.reports,
  on generated.tf line 1:
  (source code not available)

Can't configure a value for "arn": its value will be decided automatically
based on the result of applying this configuration.
...
```

For a bucket, write the few lines by hand.

## Drift: someone changed the real thing

**Drift** is a difference between the state and the real thing, made outside Terraform. Somebody changes the `purpose` tag of the reports bucket to `scratch` by hand. `terraform plan -refresh-only` shows only what changed outside:

```
Note: Objects have changed outside of Terraform

...
  # aws_s3_bucket.reports has changed
  ~ resource "aws_s3_bucket" "reports" {
        id                          = "homestay-lesson8-reports"
      ~ tags                        = {
          ~ "purpose" = "reports" -> "scratch"
            "team"    = "data"
        }
...
This is a refresh-only plan, so Terraform will not take any actions to undo
these.
...
```

Read the arrow from left to right: the state had `reports`, the real bucket now has `scratch`.

The normal `terraform plan` shows the same fact with the arrow the other way round:

```
  # aws_s3_bucket.reports will be updated in-place
  ~ resource "aws_s3_bucket" "reports" {
        id                          = "homestay-lesson8-reports"
      ~ tags                        = {
          ~ "purpose" = "scratch" -> "reports"
            "team"    = "data"
        }
...
Plan: 0 to add, 1 to change, 0 to destroy.
```

Here the arrow reads: the real bucket has `scratch`, apply will set `reports`, which is what the code says.

## Then you decide

![After a plan shows drift, the road splits. If the code is right, you apply and the real bucket goes back. If reality is right, you edit the code. Both roads end at No changes.](../../images/stage8/import_and_drift/01_two_ways_out_of_drift.png)

- **The change was wrong.** Run `terraform apply`. The code wins.
- **The change was right.** Write it into the code. Then `terraform plan` has nothing to change.

Terraform cannot know which one it is. Ask the person who made the change.

## When the change was right

Change `purpose = "reports"` to `purpose = "scratch"` in the code. Then plan:

```
aws_s3_bucket.reports: Refreshing state... [id=homestay-lesson8-reports]

No changes. Your infrastructure matches the configuration.
...
```

The code and the real bucket agree. The state file still holds the old value:

```bash
terraform state show aws_s3_bucket.reports
```

```
...
    tags                        = {
        "purpose" = "reports"
        "team"    = "data"
    }
...
```

`terraform apply -refresh-only` brings the state up to date too. Type `yes`:

```
...
Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```

After it, `state show` says `"purpose" = "scratch"`.

## apply -refresh-only

`terraform apply -refresh-only` writes the new facts into the state. It changes nothing real. It also changes nothing in your code.

So it does not accept a change by itself. After it, the state says `scratch`, the real bucket still says `scratch`, and the next plan still wants to set `reports`:

```
Plan: 0 to add, 1 to change, 0 to destroy.
```

Only an edit to the code keeps the change.

## Find drift early

Drift that nobody sees for months is hard to explain. Many teams run a plan every day in CI:

```bash
terraform plan -detailed-exitcode
echo $?
```

| Exit code | Meaning |
| --- | --- |
| 0 | no changes |
| 1 | error |
| 2 | there is something to change |

The CI job fails or sends a message when the code is 2.

On real AWS, the better fix is to stop hand changes: most people get read-only access, and changes go through Terraform.

## Common mistakes

- **Applying an import that still says `1 to change`.** It changes the real thing to match your half-written code. Here it would delete the tags.
- **`Configuration for import target does not exist`.** You wrote the import block without the resource block.
- **`Cannot import non-existent remote object`.** The `id` is wrong, or the thing was never made.
- **Using `apply -refresh-only` to keep a change.** The code still says the old value, and the next apply puts it back.
- **Applying without reading.** A normal apply removes hand changes, also the ones that were right.

Press `n` to move on.
