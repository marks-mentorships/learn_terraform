# Final exercise: A small data lake, from an empty file
#
# Linh wants the production lake. No steps this time: only what must be true at the end.
# <env> is the value of the variable "environment".
#
# Input
#   - A variable "environment" that accepts only dev and prod. It has no default.
#   - terraform.tfvars sets it to prod.
# Storage
#   - aws_s3_bucket.lake, named "homestay-final-<env>", with the tag environment = <env>
#   - The bucket has versioning on.
#   - aws_s3_bucket_public_access_block.lake turns all four public access switches on.
#   - aws_s3_object.bookings puts every CSV file in data/ under bronze/bookings/.
#     Terraform notices when a file changes.
# Access
#   - A policy "homestay-final-<env>-read": list the bucket and read bronze/. Nothing else.
#   - A role "homestay-final-<env>" that glue.amazonaws.com may take, with that policy attached.
# Outputs
#   - bucket_name and role_arn
#
# Split it over more .tf files if you like. When it is applied, run terraform fmt, then press v.

