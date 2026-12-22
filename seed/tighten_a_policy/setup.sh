docker exec tf-localstack awslocal iam delete-policy --policy-arn arn:aws:iam::000000000000:policy/homestay-loader >/dev/null 2>&1 || true
