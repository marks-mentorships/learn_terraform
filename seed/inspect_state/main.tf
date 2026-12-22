# An built this lake last month. Its state file is in this folder. The task is in answers.txt.

resource "random_pet" "lake" {
  prefix = "homestay"
  length = 2
}

resource "random_integer" "warehouse_port" {
  min = 5500
  max = 5599
}

resource "local_file" "layer" {
  for_each = toset(["bronze", "silver", "gold"])

  filename = "lake/${each.key}/README.md"
  content  = "Layer ${each.key} of ${random_pet.lake.id}\n"
}
