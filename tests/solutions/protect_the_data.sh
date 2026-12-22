python3 - <<'E'
p = "main.tf"
s = open(p).read()
s = s.replace('  name = "tf-prod-data"\n', '  name = "tf-prod-data"\n\n  lifecycle {\n    prevent_destroy = true\n  }\n')
s = s.replace('    value = var.reviewed_by\n  }\n', '    value = var.reviewed_by\n  }\n\n  lifecycle {\n    ignore_changes = [labels]\n  }\n')
open(p, "w").write(s)
E
terraform init
terraform apply -auto-approve
