# Exercise: Change a resource
#
# 1. terraform init, then terraform apply. This creates version 1 of the schema file.
# 2. Now add one more column at the end of the list below:
#      { name = "nights", type = "INTEGER" }
# 3. terraform plan      Find the line that says "forces replacement".
# 4. terraform apply     Then look at the file: cat lake/bookings.schema.json
# Apply version 1 before you edit. The check looks at the state before and after the change.

resource "local_file" "schema" {
  filename = "lake/bookings.schema.json"
  content = jsonencode([
    { name = "id", type = "INTEGER" },
    { name = "created_at", type = "TIMESTAMP" },
  ])
}
