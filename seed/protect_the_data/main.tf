# Exercise: Make a mistake impossible
#
# This is the production warehouse. A tired person can still delete its data with one command.
# 1. Add a lifecycle block with prevent_destroy = true to docker_volume.data.
# 2. The security team owns the container's label "reviewed_by" and changes its value.
#    Terraform must leave that alone: add a lifecycle block to the container with
#      ignore_changes = [labels]
# 3. terraform init, terraform apply
# 4. terraform destroy      It must stop with "Instance cannot be destroyed".
# When you have passed and want to clean up, press x: it removes the container and the volume.

resource "docker_image" "postgres" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_volume" "data" {
  name = "tf-prod-data"
}

resource "docker_container" "warehouse" {
  name  = "tf-prod-warehouse"
  image = docker_image.postgres.image_id
  env   = ["POSTGRES_PASSWORD=${var.password}"]

  volumes {
    volume_name    = docker_volume.data.name
    container_path = "/var/lib/postgresql"
  }

  labels {
    label = "reviewed_by"
    value = var.reviewed_by
  }
}

variable "password" {
  type      = string
  default   = "learn"
  sensitive = true
}

variable "reviewed_by" {
  type    = string
  default = "nobody"
}
