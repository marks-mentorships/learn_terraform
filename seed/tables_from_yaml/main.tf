# Exercise: Build resources from a YAML file
#
# tables.yaml lists the tables. Write one schema file for each table that is enabled.
# 1. Complete the local value "tables": a map from the table name to the table,
#    only for tables with enabled: true. Shape:  { for t in LIST : KEY => VALUE if CONDITION }
# 2. Write one resource local_file.table with for_each = local.tables:
#      filename   lake/<layer>/<name>.json
#      content    jsonencode of an object with  name  and  columns
# 3. terraform init, terraform apply, terraform state list
# Leave var.tables_file as it is. The check also runs your code with another YAML file.

variable "tables_file" {
  type    = string
  default = "tables.yaml"
}

locals {
  all_tables = yamldecode(file(var.tables_file))
  tables     = {} # TODO
}
