cat > main.tf <<'E'
variable "tables_file" {
  type    = string
  default = "tables.yaml"
}

locals {
  all_tables = yamldecode(file(var.tables_file))
  tables     = { for t in local.all_tables : t.name => t if t.enabled }
}

resource "local_file" "table" {
  for_each = local.tables

  filename = "lake/${each.value.layer}/${each.key}.json"
  content = jsonencode({
    name    = each.value.name
    columns = each.value.columns
  })
}
E
terraform init
terraform apply -auto-approve
