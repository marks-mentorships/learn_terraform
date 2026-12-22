# Exercise: Replace typed-in values with variables
#
# This works for dev only. Make it work for any environment.
# 1. Declare two variables in this file:
#      environment      type string, no default
#      retention_days   type number, default 30
# 2. Use them in the resource: in the file name, in "environment" and in "retention_days".
# 3. Create a new file terraform.tfvars next to this one with:  environment = "dev"
# 4. terraform init, then terraform apply. Terraform does not ask you for a value.
# 5. Try another value without changing a file:  terraform plan -var environment=prod

resource "local_file" "config" {
  filename = "lake/dev/config.json"
  content = jsonencode({
    environment    = "dev"
    retention_days = 30
  })
}
