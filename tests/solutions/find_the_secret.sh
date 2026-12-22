cat > main.tf <<'E'
resource "random_password" "warehouse" {
  length  = 20
  special = false
}

output "warehouse_password" {
  value     = random_password.warehouse.result
  sensitive = true
}
E
terraform init
terraform apply -auto-approve
echo "password = $(terraform output -raw warehouse_password)" > answers.txt
