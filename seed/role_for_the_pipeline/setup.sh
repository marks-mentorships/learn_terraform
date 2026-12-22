docker exec tf-localstack awslocal iam detach-role-policy --role-name homestay-pipeline --policy-arn arn:aws:iam::000000000000:policy/homestay-pipeline-write >/dev/null 2>&1 || true
docker exec tf-localstack awslocal iam delete-role --role-name homestay-pipeline >/dev/null 2>&1 || true
docker exec tf-localstack awslocal iam delete-policy --policy-arn arn:aws:iam::000000000000:policy/homestay-pipeline-write >/dev/null 2>&1 || true
