## Hint 1

`terraform plan` can write its result to a file. `terraform apply` can take that file instead of making a new plan.

## Hint 2

The option is `-out=release.tfplan`. If you ran a plain `terraform apply` before that, press `x`: the plan would have nothing left to do.

## Hint 3

```bash
terraform init
terraform plan -out=release.tfplan
terraform show release.tfplan
terraform apply release.tfplan
```
