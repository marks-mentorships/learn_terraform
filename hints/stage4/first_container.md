## Hint 1

You need two resources: the image, and the container that uses it. The container's `image` is a reference, not a text.

## Hint 2

The types are `docker_image` and `docker_container`. `ports` and `upload` are blocks inside the container: no equals sign, only braces. If port 8088 is taken, find the other program with `lsof -i :8088`.

## Hint 3

```hcl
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
```

The image is `resource "docker_image" "nginx"` with `name = "nginx:1.29-alpine"` and `keep_locally = true`.
