## Hint 1

Look at the entry for `random` inside `required_providers`. A new provider needs the same parts: a name, a source and a version.

## Hint 2

The name on the left is the short name, `docker` or `aws`. The source is a text with a slash in it. Save the file before you run `terraform init`. If you ran init in a tab without `source ~/learn_terraform/env.sh`, the cache stays empty: source it, delete the folder `.terraform` in the exercise folder, and run init again.

## Hint 3

```hcl
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
```

Then, in the exercise folder, run:

```bash
source ~/learn_terraform/env.sh
rm -rf .terraform
terraform init
terraform fmt
```

The `rm` line only matters if you ran init before without `env.sh`. It does no harm otherwise.
