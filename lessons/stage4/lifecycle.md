# Lifecycle rules

Tuan typed `terraform destroy` in the wrong terminal tab. **Lifecycle rules** are settings inside a resource that change how Terraform treats it.

## Terraform does what the code says

Terraform does not know that a volume holds three years of bookings. If the code says remove it, the plan says remove it. It does the same when the code is wrong. The plan warns you only if you read it.

## prevent_destroy

```hcl
resource "docker_volume" "keep" {
  name = "lesson-keep"

  lifecycle {
    prevent_destroy = true
  }
}
```

Every plan that would destroy this resource now stops with an error. That includes a replacement, such as a new `name`.

![terraform destroy in two different folders. A logs volume with no rule is erased. A prod data volume with a padlock, prevent_destroy, ends in the error Instance cannot be destroyed. Below, another person holds the labels of a container, named ignore_changes.](../../images/stage4/lifecycle/01_two_rules.png)

## Worked example

After `terraform apply` of the volume above:

```bash
terraform destroy -no-color
```

```
...
Plan: 0 to add, 0 to change, 1 to destroy.

Error: Instance cannot be destroyed

  on main.tf line 1:
   1: resource "docker_volume" "keep" {

Resource docker_volume.keep has lifecycle.prevent_destroy set, but the plan
calls for this resource to be destroyed. To avoid this error and continue
with the plan, either disable lifecycle.prevent_destroy or reduce the scope
of the plan using the -target option.
```

Nothing is destroyed. When one resource is protected, the whole destroy stops.

## The gap

The rule lives in the code. Delete the whole `resource` block and the rule is gone with it. This is the plan after removing the block above:

```
  # docker_volume.keep will be destroyed
  # (because docker_volume.keep is not in configuration)
...
Plan: 0 to add, 0 to change, 1 to destroy.
```

No error. So still read every plan.

## ignore_changes

Sometimes somebody else owns one argument. `ignore_changes` tells Terraform to set it when it creates the resource, and to leave it alone after that.

Here is a real change by hand. The container was made by Terraform, then someone ran `docker update --restart=always lesson-web`. The next plan wants to undo it:

```
  # docker_container.web will be updated in-place
  ~ resource "docker_container" "web" {
...
      ~ restart                                     = "always" -> "no"
```

With this rule in the container:

```hcl
  lifecycle {
    ignore_changes = [restart]
  }
```

the same situation gives:

```
No changes. Your infrastructure matches the configuration.
```

The list holds argument names without quotes. The rule also ignores changes that you make to that argument in your own code.

In the next exercise the ignored argument is `labels`. Docker cannot change the labels of a running container by hand (`docker update` has no option for it). The check therefore changes the label's variable and expects no changes.

## Keep the list short

`ignore_changes = all` ignores every argument. You change `env` in the code, and the plan says "No changes". It also hides **drift**, a real difference between the thing and the code that you would want to know about.

## create_before_destroy

A replacement normally destroys first, then creates. `create_before_destroy = true` reverses it: the new one first, then the old one goes. It fails when both need the same name or port:

```
Error: Unable to create container: Error response from daemon: Conflict. The container name "/lesson-web" is already in use by container "5ed1cb87bd93f8099b759c04ed9c18932fca857e18de0427466591d7e018aceb". You have to remove (or rename) that container to be able to reuse that name.
```

Docker allows one container per name.

## Common mistakes

- Putting `lifecycle` outside the resource. It goes inside the braces.
- Quoting the names: `["labels"]` is the old form. Write `[labels]`.
- Trusting `prevent_destroy` as a backup. It is not one.
- Using `ignore_changes = all` to silence a plan you do not understand.

Press `n` to move on.
