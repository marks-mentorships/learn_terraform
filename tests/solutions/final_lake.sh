echo 'environment = "prod"' > terraform.tfvars
cat > main.tf <<'E'
variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

locals {
  name = "homestay-final-${var.environment}"
}

resource "aws_s3_bucket" "lake" {
  bucket = local.name

  tags = {
    environment = var.environment
  }
}

resource "aws_s3_bucket_versioning" "lake" {
  bucket = aws_s3_bucket.lake.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "lake" {
  bucket = aws_s3_bucket.lake.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "bookings" {
  for_each = fileset("data", "*.csv")

  bucket = aws_s3_bucket.lake.id
  key    = "bronze/bookings/${each.value}"
  source = "data/${each.value}"
  etag   = filemd5("data/${each.value}")
}

data "aws_iam_policy_document" "read" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.lake.arn]
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.lake.arn}/bronze/*"]
  }
}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "read" {
  name   = "${local.name}-read"
  policy = data.aws_iam_policy_document.read.json
}

resource "aws_iam_role" "reader" {
  name               = local.name
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

resource "aws_iam_role_policy_attachment" "reader" {
  role       = aws_iam_role.reader.name
  policy_arn = aws_iam_policy.read.arn
}

output "bucket_name" {
  value = aws_s3_bucket.lake.bucket
}

output "role_arn" {
  value = aws_iam_role.reader.arn
}
E
terraform init
terraform apply -auto-approve
