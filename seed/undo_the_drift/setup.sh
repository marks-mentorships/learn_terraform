docker exec tf-localstack awslocal s3 rb s3://homestay-lake-prod --force >/dev/null 2>&1 || true
