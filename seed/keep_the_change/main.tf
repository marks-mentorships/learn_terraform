# Exercise: Keep a change made by hand
#
# This time the change is right, and the code is behind.
# 1. terraform init, terraform apply
# 2. bash finance.sh
# 3. terraform plan        It wants to remove the new tag. Do not apply that.
# 4. Add the tag to this file, and plan again. It must say "No changes".
# 5. terraform apply -refresh-only     Type yes. The state now knows about the tag too.

resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-finance"

  tags = {
    team = "data"
  }
}
