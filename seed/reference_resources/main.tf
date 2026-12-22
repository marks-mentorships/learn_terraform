# Exercise: Connect two resources
#
# A manifest says which file was delivered, and its checksum. Today both values are typed in
# by hand, and the checksum is wrong.
# 1. In local_file.manifest, replace both values with references to local_file.bookings:
#      file     its filename
#      sha256   its content_sha256
# 2. terraform init, terraform plan. The manifest content shows "(known after apply)". Why?
# 3. terraform apply. Which file does Terraform create first?

resource "local_file" "manifest" {
  filename = "lake/manifest.json"
  content = jsonencode({
    file   = "lake/bookings.csv"
    sha256 = "0000000000000000"
  })
}

resource "local_file" "bookings" {
  filename = "lake/bookings.csv"
  content  = "id,user_id,listing_id,created_at\n44,5,2,2020-01-04\n"
}
