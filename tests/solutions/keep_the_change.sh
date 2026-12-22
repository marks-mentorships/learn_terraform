terraform init
terraform apply -auto-approve
bash finance.sh
python3 - <<'E'
p = "main.tf"
s = open(p).read().replace('    team = "data"\n', '    team        = "data"\n    cost_center = "FIN-42"\n')
open(p, "w").write(s)
E
terraform apply -refresh-only -auto-approve
