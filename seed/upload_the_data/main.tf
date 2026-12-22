# Exercise: Upload a folder of files
#
# data/ holds three monthly files and a note. Upload the CSV files, and only those.
# 1. Write one resource aws_s3_object.bookings:
#      for_each   fileset("data", "*.csv")
#      bucket     aws_s3_bucket.lake.id
#      key        "bronze/bookings/<file name>"
#      source     "data/<file name>"
#      etag       filemd5 of that same path
# 2. terraform init, terraform apply
# 3. Now add this line at the end of data/bookings_2020-03.csv, and save:
#      301,5,2,2020-03-31 23:00:00,1,26.00
# 4. terraform plan. The etag tells Terraform that one file changed. Then terraform apply.

resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-raw"
}
