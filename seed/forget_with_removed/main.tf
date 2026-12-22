# Exercise: Stop managing a file, but keep it
#
# Hoa's team takes over lake/campaigns.csv. Terraform must forget the file and must not delete it.
# 1. terraform init
# 2. Delete the resource block local_file.campaigns and run terraform plan.
#    It wants to destroy the file. Do not apply that.
# 3. In its place, add a removed block:
#      removed {
#        from = ...
#        lifecycle {
#          destroy = false
#        }
#      }
# 4. terraform plan must now say that the resource "will no longer be managed by Terraform".
# 5. terraform apply, then check that the file is still there.

resource "local_file" "campaigns" {
  filename = "lake/campaigns.csv"
  content  = "campaign,clicks\nautumn,120\nwinter,310\n"
}

resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Homestay data lake\n"
}
