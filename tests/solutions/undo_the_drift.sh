terraform init
terraform apply -auto-approve
bash drift.sh
terraform plan -refresh-only
printf 'owner_now = contractor-7\nversioning_now = Suspended\n' > answers.txt
terraform apply -auto-approve
