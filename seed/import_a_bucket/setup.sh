docker exec tf-localstack awslocal s3 rb s3://homestay-legacy-exports --force >/dev/null 2>&1 || true
