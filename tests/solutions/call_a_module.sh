cat > main.tf <<'E'
module "bookings" {
  source = "./modules/dataset"
  name   = "bookings"
  owner  = "An"
}

module "daily_revenue" {
  source = "./modules/dataset"
  name   = "daily_revenue"
  owner  = "Tuan"
  layer  = "gold"
}

output "paths" {
  value = [module.bookings.path, module.daily_revenue.path]
}
E
terraform init
terraform apply -auto-approve
