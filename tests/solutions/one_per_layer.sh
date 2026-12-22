cat > main.tf <<'E'
variable "layers" {
  type    = set(string)
  default = ["bronze", "silver", "gold"]
}

resource "local_file" "layer" {
  for_each = var.layers

  filename = "lake/${each.key}/README.md"
  content  = "Layer: ${each.key}\n"
}
E
terraform init
terraform apply -auto-approve
