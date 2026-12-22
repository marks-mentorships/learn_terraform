## Hint 1

You need three things: the declarations, the places where the values are used, and a value for the variable without a default.

## Hint 2

Declare each one with a `variable` block. In a text you write `${var.environment}`. As a value on its own you write `var.environment`, without quotes. The values file must be named exactly `terraform.tfvars`.

## Hint 3

```hcl
variable "environment" {
  type = string
}

variable "retention_days" {
  type    = number
  default = 30
}
```

The file name is `"lake/${var.environment}/config.json"`. In `jsonencode`: `environment = var.environment` and `retention_days = var.retention_days`. The file `terraform.tfvars` holds one line: `environment = "dev"`.
