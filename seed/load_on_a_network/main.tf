# Exercise: Two containers on one network
#
# The loader copies bookings.csv into the warehouse and stops. It cannot find the warehouse yet.
# 1. Write docker_network.data with the name "tf-net".
# 2. Put both containers on it. Each needs:
#      networks_advanced {
#        name = docker_network.data.name
#      }
# 3. In the loader, replace the typed-in host "CHANGE_ME" with a reference to the name
#    of docker_container.warehouse. Now Terraform also knows which container comes first.
# 4. terraform init, terraform apply
# 5. docker exec tf-net-warehouse psql -U postgres -c "SELECT count(*) FROM bookings"

resource "docker_image" "postgres" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_container" "warehouse" {
  name  = "tf-net-warehouse"
  image = docker_image.postgres.image_id
  env   = ["POSTGRES_PASSWORD=learn"]
  wait  = true # apply goes on when the healthcheck passes

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -h localhost -U postgres"]
    interval = "2s"
    retries  = 20
  }
}

resource "docker_container" "loader" {
  name     = "tf-net-loader"
  image    = docker_image.postgres.image_id
  env      = ["PGPASSWORD=learn"]
  command  = ["psql", "-v", "ON_ERROR_STOP=1", "-h", "CHANGE_ME", "-U", "postgres", "-f", "/load/load.sql"]
  must_run = false # it does its job and stops
  attach   = true  # apply waits until it stops

  upload {
    file    = "/load/load.sql"
    content = file("load.sql")
  }

  upload {
    file    = "/load/bookings.csv"
    content = file("bookings.csv")
  }
}
