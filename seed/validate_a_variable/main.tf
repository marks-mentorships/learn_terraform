# Exercise: Refuse a bad value
#
# Someone ran this with environment = "prd" and retention_days = 0. Terraform accepted both.
# 1. Add a validation block to each variable. Each needs a condition and an error_message.
#      environment      only "dev", "staging" or "prod"
#      retention_days   from 1 to 365
# 2. terraform init
# 3. terraform plan -var environment=prd        must stop with your error message
#    terraform plan -var retention_days=0       must stop too
# 4. terraform apply                            with the defaults, must work

variable "environment" {
  type    = string
  default = "dev"
}

variable "retention_days" {
  type    = number
  default = 30
}

resource "local_file" "config" {
  filename = "lake/${var.environment}/config.json"
  content  = jsonencode({ retention_days = var.retention_days })
}
