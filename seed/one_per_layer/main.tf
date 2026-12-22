# Exercise: One block, many resources
#
# Three blocks do the same thing. Replace them with one block that uses for_each.
# 1. Declare a variable "layers", type set(string), default ["bronze", "silver", "gold"].
# 2. Write one resource local_file.layer with for_each = var.layers.
#    Each file is lake/<layer>/README.md with the text "Layer: <layer>" and a line break.
# 3. Delete the three old blocks.
# 4. terraform init, terraform apply, terraform state list

resource "local_file" "bronze" {
  filename = "lake/bronze/README.md"
  content  = "Layer: bronze\n"
}

resource "local_file" "silver" {
  filename = "lake/silver/README.md"
  content  = "Layer: silver\n"
}

resource "local_file" "gold" {
  filename = "lake/gold/README.md"
  content  = "Layer: gold\n"
}
