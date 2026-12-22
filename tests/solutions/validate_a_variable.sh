cat > main.tf <<'E'
variable "environment" {
  type    = string
  default = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "retention_days" {
  type    = number
  default = 30

  validation {
    condition     = var.retention_days >= 1 && var.retention_days <= 365
    error_message = "retention_days must be from 1 to 365."
  }
}

resource "local_file" "config" {
  filename = "lake/${var.environment}/config.json"
  content  = jsonencode({ retention_days = var.retention_days })
}
E
terraform init
terraform apply -auto-approve
