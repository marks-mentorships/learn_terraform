cat >> main.tf <<'E'

resource "aws_s3_object" "bookings" {
  for_each = fileset("data", "*.csv")

  bucket = aws_s3_bucket.lake.id
  key    = "bronze/bookings/${each.value}"
  source = "data/${each.value}"
  etag   = filemd5("data/${each.value}")
}
E
terraform init
terraform apply -auto-approve
echo "301,5,2,2020-03-31 23:00:00,1,26.00" >> data/bookings_2020-03.csv
terraform apply -auto-approve
