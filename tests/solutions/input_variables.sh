cat > main.tf <<'E'
variable "environment" {
  type        = string
  description = "Name of the environment, such as dev or prod"
}

variable "retention_days" {
  type        = number
  description = "Days to keep raw files"
  default     = 30
}

resource "local_file" "config" {
  filename = "lake/${var.environment}/config.json"
  content = jsonencode({
    environment    = var.environment
    retention_days = var.retention_days
  })
}
E
echo 'environment = "dev"' > terraform.tfvars
terraform init
terraform apply -auto-approve
