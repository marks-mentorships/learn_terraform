# Exercise: Use a module twice
#
# modules/dataset makes the folder of one dataset. Read modules/dataset/main.tf first:
# its variables are the inputs, its output is what you get back.
# 1. Call the module two times:
#      module "bookings"        name "bookings",        owner "An"          (keep the default layer)
#      module "daily_revenue"   name "daily_revenue",   owner "Tuan", layer "gold"
#    The source is "./modules/dataset".
# 2. Add an output "paths": a list with the path of both modules, bookings first.
# 3. terraform init      Run it again after you add a module.
# 4. terraform apply, terraform state list

