cat >> main.tf <<'E'

resource "docker_volume" "data" {
  name = "tf-warehouse-data"
}
E
python3 - <<'E'
p = "main.tf"
s = open(p).read()
s = s.replace("  healthcheck {", '  volumes {\n    volume_name    = docker_volume.data.name\n    container_path = "/var/lib/postgresql"\n  }\n\n  healthcheck {')
open(p, "w").write(s)
E
terraform init
terraform apply -auto-approve
docker exec -i tf-warehouse psql -U postgres < bookings.sql
terraform apply -auto-approve -replace=docker_container.warehouse
