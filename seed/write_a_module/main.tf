# Exercise: Write your own module
#
# This file is finished. The module it calls, modules/table_doc, is empty.
# 1. In modules/table_doc/main.tf, write:
#      variable "table"      type string
#      variable "columns"    type list(string)
#      resource "local_file" "doc"
#        filename   docs/<table>.md
#        content    "# <table>\n" and then one line "- <column>\n" for each column
#                   join() and a for expression build the lines
#      output "file"         the filename of the doc
# 2. terraform init, terraform apply, cat docs/bookings.md

variable "tables" {
  type = map(list(string))
  default = {
    bookings = ["id", "user_id", "listing_id"]
    listings = ["id", "host_id"]
  }
}

module "docs" {
  source   = "./modules/table_doc"
  for_each = var.tables

  table   = each.key
  columns = each.value
}

output "files" {
  value = [for doc in module.docs : doc.file]
}
