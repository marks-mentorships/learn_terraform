# Exercise: Adopt a bucket that already exists
#
# 1. bash make_bucket.sh      It makes the bucket the way Bao did, by hand in 2019.
# 2. Write an import block:
#      import {
#        to = aws_s3_bucket.exports
#        id = "homestay-legacy-exports"
#      }
# 3. Write the resource aws_s3_bucket.exports with only the bucket name.
# 4. terraform init, terraform plan. It wants to import 1 and change 1: it would delete two tags.
# 5. Add the tags from the plan to your resource, until the plan says:
#      1 to import, 0 to add, 0 to change, 0 to destroy
# 6. terraform apply

