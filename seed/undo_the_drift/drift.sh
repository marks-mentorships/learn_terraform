# Plays a colleague who changes production by hand. Do not read it before you have the answers.
aws="docker exec tf-localstack awslocal"
$aws s3api put-bucket-tagging --bucket homestay-lake-prod --tagging 'TagSet=[{Key=team,Value=data},{Key=owner,Value=contractor-7}]'
$aws s3api put-bucket-versioning --bucket homestay-lake-prod --versioning-configuration Status=Suspended
echo "Someone changed something in production."
