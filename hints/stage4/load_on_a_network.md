## Hint 1

On a shared network, a container's name is also its host name. The loader has a made-up host name in its `command`.

## Hint 2

There are three edits: a `docker_network` resource, the same `networks_advanced` block in both containers, and one reference in the `command` list. The reference has no quotes, although the words around it have them.

## Hint 3

```hcl
resource "docker_network" "data" {
  name = "tf-net"
}
```

In both containers:

```hcl
  networks_advanced {
    name = docker_network.data.name
  }
```

In the command, `"CHANGE_ME"` becomes `docker_container.warehouse.name`.
