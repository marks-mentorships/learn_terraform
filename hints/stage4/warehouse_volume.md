## Hint 1

The volume is a resource of its own. The container only says where to mount it.

## Hint 2

Add a `docker_volume`, and a `volumes` block inside the container that refers to the volume's name. Load the data after the apply, and replace the container after the load.

## Hint 3

```hcl
resource "docker_volume" "data" {
  name = "tf-warehouse-data"
}
```

Inside the container:

```hcl
  volumes {
    volume_name    = docker_volume.data.name
    container_path = "/var/lib/postgresql"
  }
```

Then do steps 3 to 6 of the task, in that order.
