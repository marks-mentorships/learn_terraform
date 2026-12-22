cat > main.tf <<'E'
module "lake" {
  source  = "./modules/lake"
  company = "homestay"
}

moved {
  from = random_pet.name
  to   = module.lake.random_pet.name
}

moved {
  from = local_file.readme
  to   = module.lake.local_file.readme
}

output "bucket_name" {
  value = module.lake.bucket_name
}
E
terraform init
terraform apply -auto-approve
