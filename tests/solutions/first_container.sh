cat > main.tf <<'E'
locals {
  page = "<h1>Homestay data catalogue</h1>\n"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.29-alpine"
  keep_locally = true
}

resource "docker_container" "docs" {
  name  = "tf-docs"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8088
    ip       = "127.0.0.1"
  }

  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = local.page
  }
}
E
terraform init
terraform apply -auto-approve
