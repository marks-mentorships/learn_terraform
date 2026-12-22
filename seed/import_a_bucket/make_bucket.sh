# Plays the person who made a bucket by hand, years ago.
aws="docker exec tf-localstack awslocal"
$aws s3 mb s3://homestay-legacy-exports
$aws s3api put-bucket-tagging --bucket homestay-legacy-exports --tagging 'TagSet=[{Key=team,Value=data},{Key=owner,Value=Bao}]'
$aws s3api put-object --bucket homestay-legacy-exports --key 2019/bookings.csv
