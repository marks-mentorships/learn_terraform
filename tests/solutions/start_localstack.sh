python3 - <<'E'
p = "main.tf"
s = open(p).read().replace("localhost:9999", "localhost:4566")
s += '\noutput "account_id" {\n  value = data.aws_caller_identity.me.account_id\n}\n'
open(p, "w").write(s)
E
terraform init
terraform apply -auto-approve
