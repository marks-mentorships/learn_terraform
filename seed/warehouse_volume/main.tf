# Exercise: Keep the data when the container goes
#
# This warehouse loses its tables whenever Terraform replaces the container.
# 1. Write docker_volume.data with the name "tf-warehouse-data".
# 2. In the container, add a volumes block:
#      volume_name      docker_volume.data.name
#      container_path   "/var/lib/postgresql"
# 3. terraform init, terraform apply
#    If apply says "container failed to be in healthy state", read:  docker logs tf-warehouse
# 4. Load three bookings:
#      docker exec -i tf-warehouse psql -U postgres < bookings.sql
# 5. Replace the container on purpose:
#      terraform apply -replace=docker_container.warehouse
# 6. The rows must still be there:
#      docker exec tf-warehouse psql -U postgres -c "SELECT * FROM bookings"

resource "docker_image" "postgres" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_container" "warehouse" {
  name  = "tf-warehouse"
  image = docker_image.postgres.image_id
  env   = ["POSTGRES_PASSWORD=learn"]
  wait  = true

  ports {
    internal = 5432
    external = 5544
    ip       = "127.0.0.1"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -h localhost -U postgres"]
    interval = "2s"
    retries  = 20
  }
}
