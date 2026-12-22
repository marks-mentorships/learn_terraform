# This configuration is finished. You write its tests, in tests/naming.tftest.hcl.

variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

output "bucket_name" {
  value = "homestay-lake-${var.environment}"
}
