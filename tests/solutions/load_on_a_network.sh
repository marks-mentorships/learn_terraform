python3 - <<'E'
p = "main.tf"
s = open(p).read()
net = "\n  networks_advanced {\n    name = docker_network.data.name\n  }\n"
s = s.replace("  healthcheck {", net.lstrip("\n") + "\n  healthcheck {", 1)
s = s.replace('  attach   = true  # apply waits until it stops\n', '  attach   = true  # apply waits until it stops\n' + net)
s = s.replace('"CHANGE_ME"', "docker_container.warehouse.name")
s += '\nresource "docker_network" "data" {\n  name = "tf-net"\n}\n'
open(p, "w").write(s)
E
terraform init
terraform apply -auto-approve
