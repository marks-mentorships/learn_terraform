terraform init
n=$(terraform state list | wc -l | tr -d ' ')
lake=$(terraform show -json | python3 -c 'import json,sys; print([r for r in json.load(sys.stdin)["values"]["root_module"]["resources"] if r["type"]=="random_pet"][0]["values"]["id"])')
port=$(terraform show -json | python3 -c 'import json,sys; print([r for r in json.load(sys.stdin)["values"]["root_module"]["resources"] if r["type"]=="random_integer"][0]["values"]["result"])')
printf 'resources = %s\nlake_id = %s\nport = %s\n' "$n" "$lake" "$port" > answers.txt
