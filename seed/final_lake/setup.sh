# A bucket with versioning is only empty when every old version is gone.
aws="docker exec tf-localstack awslocal"
for list in Versions DeleteMarkers; do
  $aws s3api list-object-versions --bucket homestay-final-prod --query "$list[].[Key,VersionId]" --output text 2>/dev/null |
    while read -r key version; do
      [ -n "$version" ] && $aws s3api delete-object --bucket homestay-final-prod --key "$key" --version-id "$version" >/dev/null 2>&1
    done || true
done
docker exec tf-localstack awslocal s3 rb s3://homestay-final-prod --force >/dev/null 2>&1 || true
docker exec tf-localstack awslocal iam detach-role-policy --role-name homestay-final-prod --policy-arn arn:aws:iam::000000000000:policy/homestay-final-prod-read >/dev/null 2>&1 || true
docker exec tf-localstack awslocal iam delete-role --role-name homestay-final-prod >/dev/null 2>&1 || true
docker exec tf-localstack awslocal iam delete-policy --policy-arn arn:aws:iam::000000000000:policy/homestay-final-prod-read >/dev/null 2>&1 || true
