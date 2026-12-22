terraform init
terraform plan -out=release.tfplan
terraform apply release.tfplan
