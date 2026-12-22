# Containers as resources

Linh wants a small warehouse on every analyst's laptop. You know `docker run`. Here Terraform runs the containers, so the setup is written down and can be repeated.

## Terraform talks to your Docker

The **docker provider** asks the Docker on your computer to create things. It does not follow `docker context`. So run this once in every new terminal tab:

```bash
source ~/learn_terraform/env.sh
```

It sets `DOCKER_HOST`, the address where Docker listens. Docker must be running.

## The image

```hcl
resource "docker_image" "web" {
  name         = "nginx:1.29-alpine"
  keep_locally = true
}
```

`docker_image` pulls an image. `keep_locally = true` means that `terraform destroy` leaves the image on your computer. The next exercise does not download it again.

## The container

```hcl
resource "docker_container" "web" {
  name  = "lesson-web"
  image = docker_image.web.image_id

  ports {
    internal = 80
    external = 8090
    ip       = "127.0.0.1"
  }
}
```

- `image` is a reference. Terraform pulls the image before it creates the container.
- `ports` is a block: braces, no equals sign. Port 8090 on your computer goes to port 80 in the container.
- `env` sets environment variables, as a list: `env = ["TEAM=data"]`.
- `upload` is a block too. It writes a text into a file in the container, with `file` and `content`.

![Terraform at the top creates three resources. The lesson-db container and the lesson-loader container are dashed boxes. The loader reaches lesson-db by its name over the network. The volume lesson-data under lesson-db stays.](../../images/stage4/docker_provider/01_what_stays.png)

## Worked example

The two blocks above are the whole `main.tf`, with a `providers.tf` next to it. Do the same in a scratch folder of your own if you want to follow along. After `terraform init`:

```bash
terraform plan -no-color
```

```
Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # docker_container.web will be created
  + resource "docker_container" "web" {
...
      + name                                        = "lesson-web"
...
      + ports {
          + external = 8090
          + internal = 80
          + ip       = "127.0.0.1"
          + protocol = "tcp"
        }
    }

  # docker_image.web will be created
...
Plan: 2 to add, 0 to change, 0 to destroy.
```

After `terraform apply`, `curl -s localhost:8090` answers with the nginx welcome page.

Now change `external` from 8090 to 8091 and plan again:

```
-/+ destroy and then create replacement

Terraform will perform the following actions:

  # docker_container.web must be replaced
-/+ resource "docker_container" "web" {
...
      ~ ports {
          ~ external = 8090 -> 8091 # forces replacement
            # (3 unchanged attributes hidden)
        }
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

`-/+` means: destroy the container, then create a new one. The line with `# forces replacement` says why.

## Data must live somewhere else

Most changes to a container replace it: ports, env, image, upload. A few settings, such as `restart`, change in place. Whatever a container wrote inside itself is lost with it.

A **volume** is storage that Docker keeps outside the container. It is a resource of its own:

```hcl
resource "docker_volume" "data" {
  name = "lesson-data"
}
```

The container mounts it with a `volumes` block:

```hcl
  volumes {
    volume_name    = docker_volume.data.name
    container_path = "/var/lib/postgresql"
  }
```

The `postgres:18` image keeps its data under `/var/lib/postgresql`. Older versions used `/var/lib/postgresql/data`, and many guides still show that path. With `postgres:18-alpine`, a volume mounted on the old path makes the container stop with an error. Terraform does not show that error. The section "Wait until the database answers" says how to find it.

## Containers find each other by name

A **network** connects containers. On a network that you made yourself, a container's name is also its host name.

```hcl
resource "docker_network" "lesson" {
  name = "lesson-net"
}
```

Each container that joins it has this block:

```hcl
  networks_advanced {
    name = docker_network.lesson.name
  }
```

A container outside the network cannot find the name. This is what `psql` in such a container says:

```
psql: error: could not translate host name "lesson-db" to address: Name does not resolve
```

## Wait until the database answers

A container can run while the database in it is still starting. A **healthcheck** is a command that Docker runs to ask "are you ready?". With `wait = true`, apply goes on only when the healthcheck passes.

```hcl
  wait = true

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -h localhost -U postgres"]
    interval = "2s"
    retries  = 20
  }
```

`wait = true` needs a healthcheck. Without one, this provider version stops the apply with an error.

If the container stops or never gets ready, `apply` waits for about a minute. Then it says only this:

```
Error: container failed to be in healthy state
```

The reason is in the log of the container. For a container named `lesson-db`, read it with `docker logs lesson-db`. Fix `main.tf` and run `terraform apply` again. Terraform then replaces the broken container.

## Make it again on purpose

Sometimes you want a fresh container although nothing changed. `-replace` takes an address:

```bash
terraform apply -replace=docker_container.db
```

The plan shows `-/+` for that one resource. The named volume it mounts is not touched.

## Honest note

For a few containers on one laptop, `docker compose` is simpler. Docker is here because it is a cheap place to practise. Plans, replacements and references work the same way with cloud resources. There, a replaced database costs money and can lose data.

## Common mistakes

- Writing `ports = { ... }`. It is a block, so there is no equals sign.
- Writing `image = "docker_image.web.image_id"` in quotes. That is a text, not a reference.
- Keeping data in a container without a volume, then changing one setting.
- Mounting the postgres 18 volume at `/var/lib/postgresql/data`.
- Forgetting `source env.sh`, so the provider cannot find Docker.
- Using a port that another program holds. Find it with `lsof -i :8088`.

Press `n` to move on.
