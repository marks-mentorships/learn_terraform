# Install the tools

You need Terraform now. You need Docker later.

## Terraform on a Mac

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

## Terraform on Windows (WSL)

Run this in Ubuntu, not in PowerShell. It adds HashiCorp's package list and then installs Terraform.

```bash
sudo apt update && sudo apt install -y wget gpg lsb-release
wget -qO- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y terraform
```

## Check the version

```bash
terraform version
```

The version must be 1.11 or newer, and below 2.

## Docker and disk space

You do not need Docker before Stage 4. You set it up in the Docker course. Keep about 1 GB of disk free for providers now, and about 2.5 GB more for Docker images later.

## Two terminal tabs

You work with two tabs.

- **Tab 1** runs the course, `terraform-learn`. There you press `l` to read a lesson, `v` to check your work and `n` to go on. Press Enter after each key.
- **Tab 2** is where you run Terraform. Each exercise has its own folder, `playground/<id>/`. `<id>` is the name of the exercise, such as `first_file`.

**Mac:** open a new tab with Cmd + T.

**WSL:** in Windows Terminal, open a new tab with Ctrl + Shift + D.

![Two terminal tabs side by side. Tab 1 runs terraform-learn with the keys l, v and n. Tab 2 is in playground/first_file and runs terraform init, plan and apply. An arrow from each tab goes to one shared box named .providers.](../../images/stage0/install_tools/01_two_tabs.png)

## Set up tab 2

Run this once in **every** new second tab:

```bash
source ~/learn_terraform/env.sh
```

It sets these things for this tab:

- **Provider cache.** A provider is a plugin that Terraform downloads. The cache is one shared folder, `.providers/`, so you download each provider once and not once per exercise.
- **Where Docker listens.** Terraform's Docker provider cannot find this by itself on every computer.
- It also turns off the "a new version is available" messages.

## Try it

Open tab 2 and run these commands:

```bash
source ~/learn_terraform/env.sh
terraform version
```

This is the output on one Mac, run in an empty folder:

```text
Ready. Providers are cached in /Users/you/learn_terraform/.providers
Terraform v1.16.1
on darwin_arm64
```

Your folder, version and system can differ. Linux in WSL shows `linux_amd64` or `linux_arm64`.

## Start an exercise again

In tab 1, `x` deletes the exercise folder and builds it new. From Stage 4 on, it also removes that exercise's own containers or buckets.

## The internet

`terraform init` prepares a folder and fetches its providers. It needs the internet **each time**, even when the providers are in the cache, because it asks `registry.terraform.io` which versions exist. The course's checks (`v`) work without the internet.

The first `init` in a folder also writes the **lock file**, `.terraform.lock.hcl`. It records the exact version of each provider. Later runs of `init` use the same versions.

## Tidy up a file

In the next exercise you add lines to a Terraform file. The file has blocks between `{` and `}`, and lines of the form `name = value`. Copy the shape of the lines that are already there. The next lesson explains it.

`terraform fmt` lines up the spaces in the `.tf` files of the folder you are in. It prints the names of the files it changed. Before:

```hcl
    local = {
      source = "hashicorp/local"
      version = "2.9.1"
    }
```

After `terraform fmt`:

```hcl
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
```

Some checks in this course ask for a formatted file.

## Common mistakes

- Forgetting `source ~/learn_terraform/env.sh` in a new tab. Terraform then downloads providers into the exercise folder.
- Running Terraform in the wrong folder. Check with `pwd`.
- Installing Terraform in Windows and then using it in WSL. Install it inside Ubuntu.

Press `n` to move on.
