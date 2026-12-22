# A finished module: the same two resources as in ../../main.tf. Do not change it.

variable "company" {
  type = string
}

resource "random_pet" "name" {
  prefix = "${var.company}-lake"
  length = 2
}

resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Bucket: ${random_pet.name.id}\n"
}

output "bucket_name" {
  value = random_pet.name.id
}
