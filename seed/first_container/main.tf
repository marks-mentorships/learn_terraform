# Exercise: Run a container with Terraform
#
# Serve the team's data catalogue page on http://localhost:8088.
# 1. Write docker_image.nginx: name "nginx:1.29-alpine", keep_locally = true.
# 2. Write docker_container.docs:
#      name    "tf-docs"
#      image   docker_image.nginx.image_id
#      a ports block:    internal 80, external 8088, ip "127.0.0.1"
#      an upload block:  file "/usr/share/nginx/html/index.html", content local.page
# 3. source ~/learn_terraform/env.sh, terraform init, terraform apply
# 4. Open http://localhost:8088

locals {
  page = "<h1>Homestay data catalogue</h1>\n"
}
