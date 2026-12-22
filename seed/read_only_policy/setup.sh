docker exec tf-localstack awslocal iam delete-policy --policy-arn arn:aws:iam::000000000000:policy/homestay-gold-read >/dev/null 2>&1 || true
