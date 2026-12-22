cat > main.tf <<'E'
resource "random_pet" "lake_name" {
  prefix = "homestay-lake"
  length = 2
}

moved {
  from = random_pet.bucket
  to   = random_pet.lake_name
}

output "bucket_name" {
  value = random_pet.lake_name.id
}
E
terraform init
terraform apply -auto-approve
