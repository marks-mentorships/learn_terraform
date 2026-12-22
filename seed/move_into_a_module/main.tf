# Exercise: Move resources into a module
#
# The two resources below exist already: look at the state. The same code now lives in
# modules/lake. Switch to the module, and keep the bucket name that everybody uses.
# 1. Replace both resource blocks with  module "lake"  (source "./modules/lake", company "homestay").
# 2. Point the output at the module.
# 3. Add two moved blocks. An address inside a module starts with module.lake.
# 4. terraform init, then terraform plan. It must say 0 to add, 0 to change, 0 to destroy.
# 5. terraform apply

resource "random_pet" "name" {
  prefix = "homestay-lake"
  length = 2
}

resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Bucket: ${random_pet.name.id}\n"
}

output "bucket_name" {
  value = random_pet.name.id
}
