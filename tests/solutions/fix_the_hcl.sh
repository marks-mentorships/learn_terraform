cat > main.tf <<'E'
resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = <<-EOT
    # Homestay data lake
    Owner: ${local.owner}
  EOT
}

locals {
  owner = "data-team"
}
E
terraform init
terraform validate
