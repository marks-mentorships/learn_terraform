# Exercise: Rename without rebuilding
#
# random_pet.bucket made the name of the team's bucket. It is already in the state.
# The label "bucket" is confusing. Rename it to "lake_name", and keep the generated name.
# 1. terraform init
# 2. In this file, rename the resource to random_pet.lake_name. Fix the output too.
# 3. terraform plan. It wants to destroy one and create one: the team would get a new bucket name.
# 4. Add a moved block that says where the resource went, and plan again:
#      moved {
#        from = ...
#        to   = ...
#      }
#    Now the plan must say 0 to add, 0 to change, 0 to destroy.
# 5. terraform apply

resource "random_pet" "bucket" {
  prefix = "homestay-lake"
  length = 2
}

output "bucket_name" {
  value = random_pet.bucket.id
}
