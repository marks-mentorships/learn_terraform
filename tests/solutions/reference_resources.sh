cat > main.tf <<'E'
resource "local_file" "manifest" {
  filename = "lake/manifest.json"
  content = jsonencode({
    file   = local_file.bookings.filename
    sha256 = local_file.bookings.content_sha256
  })
}

resource "local_file" "bookings" {
  filename = "lake/bookings.csv"
  content  = "id,user_id,listing_id,created_at\n44,5,2,2020-01-04\n"
}
E
terraform init
terraform apply -auto-approve
