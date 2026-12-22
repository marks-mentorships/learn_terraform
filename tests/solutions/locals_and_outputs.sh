cat > main.tf <<'E'
variable "environment" {
  type    = string
  default = "dev"
}

locals {
  prefix = "homestay-${var.environment}"
}

resource "local_file" "report" {
  filename = "out/${local.prefix}-report.csv"
  content  = "city,bookings\nHanoi,3\n"
}

resource "local_file" "log" {
  filename = "out/${local.prefix}.log"
  content  = "created by ${local.prefix}\n"
}

output "prefix" {
  value = local.prefix
}

output "report_file" {
  value = local_file.report.filename
}
E
terraform init
terraform apply -auto-approve
