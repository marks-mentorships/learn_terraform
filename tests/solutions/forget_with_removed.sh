cat > main.tf <<'E'
removed {
  from = local_file.campaigns
  lifecycle {
    destroy = false
  }
}

resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Homestay data lake\n"
}
E
terraform init
terraform apply -auto-approve
