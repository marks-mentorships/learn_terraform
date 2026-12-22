docker exec tf-localstack awslocal s3 rm s3://homestay-tfstate/lake/ --recursive >/dev/null 2>&1 || true
