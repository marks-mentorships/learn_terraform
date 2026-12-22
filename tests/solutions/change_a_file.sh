terraform init
terraform apply -auto-approve
cat > main.tf <<'E'
resource "local_file" "schema" {
  filename = "lake/bookings.schema.json"
  content = jsonencode([
    { name = "id", type = "INTEGER" },
    { name = "created_at", type = "TIMESTAMP" },
    { name = "nights", type = "INTEGER" },
  ])
}
E
terraform apply -auto-approve
