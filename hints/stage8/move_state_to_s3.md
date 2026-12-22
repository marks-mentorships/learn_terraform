## Hint 1

Read the four steps at the top of `main.tf` in order. A backend is set inside a `terraform` block. `main.tf` may have its own `terraform` block next to the one in `providers.tf`. The lesson page shows the shape.

## Hint 2

Make the bucket first. Then write a `backend "s3"` block with the four arguments from step 2. Everything that belongs to LocalStack is already in `localstack.hcl`, so pass that file to `terraform init` with `-backend-config`. Answer `yes` when it asks to copy the state. If it asks you to choose between `-migrate-state` and `-reconfigure`, choose `-migrate-state`: it keeps the state.

## Hint 3

```
terraform {
  backend "s3" {
    bucket       = "homestay-tfstate"
    key          = "lake/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
```

```bash
docker exec tf-localstack awslocal s3 mb s3://homestay-tfstate
terraform init -backend-config=localstack.hcl
```

Type `yes` at the question.
