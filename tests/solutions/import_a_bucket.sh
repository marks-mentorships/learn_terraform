bash make_bucket.sh
cat > main.tf <<'E'
import {
  to = aws_s3_bucket.exports
  id = "homestay-legacy-exports"
}

resource "aws_s3_bucket" "exports" {
  bucket = "homestay-legacy-exports"

  tags = {
    team  = "data"
    owner = "Bao"
  }
}
E
terraform init
terraform apply -auto-approve
