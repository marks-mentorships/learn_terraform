cat > main.tf <<'E'
resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-dev"

  tags = {
    team        = "data"
    environment = "dev"
  }
}

output "bucket_arn" {
  value = aws_s3_bucket.lake.arn
}
E
terraform init
terraform apply -auto-approve
