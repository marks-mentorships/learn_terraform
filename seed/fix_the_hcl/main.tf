# Exercise: Fix the HCL
#
# This file has four mistakes. Terraform does not report them all at once.
# 1. terraform init          It stops at the first mistakes. Read the file name and line number.
# 2. Fix what it names, and run init again until it says "successfully initialized".
# 3. terraform validate      Fix the rest, until it says "Success!".
# 4. terraform fmt           It lines up the spaces for you.
# Keep the file name lake/README.md, the text and the owner as they are. Do not apply yet.

resource "local_files" "readme" {
  file_name = "lake/README.md"
  content = <<-EOT
    # Homestay data lake
    Owner: ${local.owner}
  EOT
}

local {
  owner = data-team
}
