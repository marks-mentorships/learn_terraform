cat > main.tf <<'E'
resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Homestay data lake\n"
}
E
terraform init
terraform apply -auto-approve
