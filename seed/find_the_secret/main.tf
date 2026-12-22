# Exercise: Find the secret
#
# 1. terraform init, then terraform plan. Terraform refuses: the output holds a secret.
# 2. Mark the output as sensitive, then terraform apply. The value is hidden on the screen.
# 3. Now open terraform.tfstate in your editor and search for "result".
#    Copy the password you find there into answers.txt.
# "Sensitive" hides a value from the screen. It does not hide it from the state file.

resource "random_password" "warehouse" {
  length  = 20
  special = false
}

output "warehouse_password" {
  value = random_password.warehouse.result
}
