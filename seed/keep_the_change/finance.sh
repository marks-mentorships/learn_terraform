# Plays the finance team. They add a tag so that the bill goes to the right place.
docker exec tf-localstack awslocal s3api put-bucket-tagging --bucket homestay-lake-finance --tagging 'TagSet=[{Key=team,Value=data},{Key=cost_center,Value=FIN-42}]'
echo "Finance added a tag."
