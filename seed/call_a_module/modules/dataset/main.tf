# A finished module. Read it, but do not change it.

variable "name" {
  type        = string
  description = "Table name, such as bookings"
}

variable "layer" {
  type        = string
  description = "bronze, silver or gold"
  default     = "bronze"
}

variable "owner" {
  type        = string
  description = "Who answers questions about this data"
}

resource "local_file" "readme" {
  filename = "lake/${var.layer}/${var.name}/README.md"
  content  = "${var.name}: ask ${var.owner}\n"
}

output "path" {
  description = "Folder of the dataset"
  value       = dirname(local_file.readme.filename)
}
