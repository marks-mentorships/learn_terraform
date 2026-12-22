cat > modules/table_doc/main.tf <<'E'
variable "table" {
  type = string
}

variable "columns" {
  type = list(string)
}

resource "local_file" "doc" {
  filename = "docs/${var.table}.md"
  content  = join("", ["# ${var.table}\n"], [for c in var.columns : "- ${c}\n"])
}

output "file" {
  value = local_file.doc.filename
}
E
terraform init
terraform apply -auto-approve
