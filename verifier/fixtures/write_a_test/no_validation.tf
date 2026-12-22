variable "environment" {
  type = string
}

output "bucket_name" {
  value = "homestay-lake-${var.environment}"
}
