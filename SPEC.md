# Learn Terraform: course design

The design record for `terraform-learn`. Builders write the lessons, hints, quizzes and drawings from this file. `CLAUDE.md` says how to write them. `curriculum.yaml` is the course order that the engine reads.

The scaffolds, solutions, fixtures and the verifier are already in the repo (`seed/`, `tests/solutions/`, `verifier/`, `data/`, `setup/`, `env.sh`). They were run together on 2026-12-22: every untouched scaffold fails, also after `terraform apply`, and every solution passes. If you change one of them, run it again and update this file.

## The course

- **For:** students and people early in their career who want a data analyst, analytics engineer or data engineer job. They have used the terminal, git and Docker. They have never used Terraform or AWS.
- **After it:** the learner can read a plan, write and change a small configuration, explain what the state is for, use modules, and build a data lake bucket with a least-privilege policy. They know what to do when reality and code disagree.
- **Story:** the homestay booking company in Hanoi from the analytics-stack comic. Linh is the founder. Tuan, An, Hoa and Bao appear as colleagues who built, renamed or clicked something. The learner is the first person to put the setup into code. Booking 44 (user 5, listing 2, 2020-01-04) is the comic's booking.
- **Teaching idea:** Terraform is easy to start and dangerous to use without reading. So the plan comes before the cloud: four stages use only files, where a mistake costs nothing. Every later stage repeats the same three commands on something bigger. Several exercises have a wrong path that runs without an error and is still wrong, and the check catches it.
- **No cloud account and no bill.** Stages 6 to 9 use LocalStack, a pretend AWS in one container.

| Stage | Lessons | Exercises | Needs |
| --- | --- | --- | --- |
| 0 Setup | 3 | 2 | Terraform |
| 1 Plan, apply, destroy | 2 | 5 | Terraform |
| 2 State | 2 | 4 | Terraform |
| 3 Variables and loops | 2 | 5 | Terraform |
| 4 Docker: a local warehouse | 2 | 4 | Terraform and Docker |
| 5 Modules | 1 | 3 | Terraform |
| 6 A data lake on LocalStack | 2 | 4 | Terraform, Docker and LocalStack |
| 7 Who may do what: IAM | 1 | 3 | Terraform, Docker and LocalStack |
| 8 Shared state, import and drift | 2 | 4 | Terraform, Docker and LocalStack |
| 9 Working in a team | 2 | 3 | Terraform; Docker and LocalStack for the final exercise |
| **Total (56 items)** | **19** | **37** | |

A quiz follows each stage. The last item of a stage carries it.

Left out on purpose: provisioners, dynamic blocks, workspaces, `terraform_remote_state` as an exercise, HCP Terraform, ephemeral values and write-only arguments. The lessons name them where a learner would meet them.

## Pinned versions

| Tool | Version | Where it is pinned |
| --- | --- | --- |
| Terraform CLI | `>= 1.11.0, < 2.0.0` | `required_version` in every `providers.tf` |
| `hashicorp/local` | `2.9.1` | `providers.tf` and the lock files |
| `hashicorp/random` | `3.9.1` | same |
| `kreuzwerker/docker` | `4.7.0` | same |
| `hashicorp/aws` | `6.75.0` | same |
| LocalStack | `localstack/localstack:4.14.0` | `setup/compose.yaml` |
| Postgres | `postgres:18-alpine` | `seed/*/main.tf` |
| nginx | `nginx:1.29-alpine` | `seed/first_container` |
| Python | `>=3.11` | `pyproject.toml` |

The four providers were the newest releases on registry.terraform.io on 2026-12-22. Terraform 1.17.3 was the newest CLI.

What was tested where:

- macOS arm64, Terraform 1.17.3: all 37 exercises.
- macOS arm64, Terraform 1.16.1: all 37 exercises, and the 24 other answers in `tests/test_solutions.py`.
- macOS arm64, Terraform 1.11.4 (the lower limit): the same Terraform-only exercises, plus `warehouse_volume` and `protect_the_data`.
- Linux arm64 container, Terraform 1.17.3, Python 3.13: the Terraform-only exercises.
- Not tested: WSL itself, Linux x86_64, Docker Desktop (the Mac used OrbStack).

**LocalStack must stay on 4.14.0.** It is the last version that starts without an account. The project's GitHub repository is archived. Image `2026.12.0` was tried: it stops with exit code 55 and asks for `LOCALSTACK_AUTH_TOKEN`. Never write `latest`. If the AWS provider is upgraded, run Stages 6 to 9 again, because 4.14.0 will not change any more.

The only Python dependency is `learn_engine`, pinned to a tag. It brings pytest and markdown. No boto3: the verifier asks LocalStack through `awslocal` inside its container.

## What the learner needs

`requires:` in `curriculum.yaml` holds this for the engine's `terraform-learn doctor`. `doctor` cannot check a Terraform version; `required_version` in every `providers.tf` does. It reports Docker as missing also to a learner who is still in Stages 0 to 3, and port 4566 as busy while LocalStack runs. Both are expected.

| Need | From | For |
| --- | --- | --- |
| Python 3.11+, `uv`, `git` | Stage 0 | the course itself |
| `terraform` 1.11+ | Stage 0 | every stage |
| Internet | every `terraform init` | see "Facts" below |
| Docker, running | Stage 4, and Stages 6 to 9 | containers and LocalStack |
| Free ports 8088, 5544, 4566 | Stages 4, 4, 6 | nginx, Postgres, LocalStack |
| About 3.5 GB of disk | Stages 0, 4, 6 | providers 850 MB, images 2.3 GB |

No AWS account, no AWS CLI, no `psql` and no Graphviz.

## Files

| Path | What it holds |
| --- | --- |
| `seed/<id>/` | The exercise folder as the learner gets it. The engine copies it to `playground/<id>/`. |
| `seed/<id>/setup.sh` | Runs in the new folder and is then deleted. Here it removes the containers, buckets or roles of an earlier try. |
| `seed/<id>/terraform.tfstate` | In five exercises: a real state, made once with `terraform apply`, so that names and answers are the same for everybody. |
| `playground/<id>/` | The learner's copy, ignored by git. `exercise:` points into it. |
| `tests/solutions/<id>.sh` | The reference solution. Runs inside `playground/<id>/`. |
| `verifier/terraform.py` | The course's only verifier. |
| `verifier/fixtures/<id>/` | Files that only the verifier uses. |
| `env.sh` | Sets the shared provider cache and `DOCKER_HOST`. The learner sources it. |
| `setup/compose.yaml` | LocalStack. |
| `.providers/` | The provider cache, ignored by git. |
| `data/make_data.py`, `data/*.csv` | The bookings files and their generator. |
| `cli/main.py`, `pyproject.toml`, `uv.lock` | The course command, on learn_engine v0.1.2. |
| `build_lessons.py` | Builds `lessons/**/*.md` to HTML. |
| `drawings/render.mjs`, `drawings/src/` | Renders the drawings to `images/`. |
| `tests/` | See "Tests". |
| `lessons/`, `hints/`, `quiz/` | One file per lesson, exercise and stage, written from this document. |

There are no separate exercise pages. The task is the comment at the top of the file the learner edits. That fits the engine: it prints the `exercise:` path with "Open the file for step-by-step instructions".

There is no `original:`. With `playground=True`, the `x` key deletes `playground/<id>/` and copies the seed again, state included. That is why `setup.sh` must clean up outside the folder: after `x`, Terraform no longer knows the old containers and buckets.

## The engine settings

This is `cli/main.py`.

```python
"""terraform-learn: infrastructure as code for data teams."""

import subprocess
from pathlib import Path

from learn_engine import Course, Hooks, run, run_command
from verifier.terraform import TerraformVerifier, docker_host

ROOT = Path(__file__).resolve().parent.parent
CONTAINERS = ["tf-docs", "tf-warehouse", "tf-net-loader", "tf-net-warehouse", "tf-prod-warehouse"]
VOLUMES = ["tf-warehouse-data", "tf-prod-data"]


def remove_containers(course: Course, yes: bool) -> None:
    for command in (["docker", "rm", "-f", "-v", *CONTAINERS], ["docker", "volume", "rm", *VOLUMES],
                    ["docker", "network", "rm", "tf-net"]):
        subprocess.run(command, capture_output=True)  # not there is fine
    run_command(["docker", "compose", "-f", "setup/compose.yaml", "down"], cwd=course.root)


app = run(
    ROOT,
    name="terraform-learn",
    verifiers={"terraform": TerraformVerifier},
    hooks=Hooks(reset_steps=[remove_containers]),
    reset_warning="It also removes the course's containers, volumes and LocalStack.",
    playground=True,
    seed_env=docker_host(),
)

if __name__ == "__main__":
    app()
```

`seed_env` matters: the engine runs `setup.sh` with an empty home folder, so the docker command inside it no longer knows the learner's Docker context.

With learn_engine v0.1.1 the course starts, lists 56 items, and `reset --yes` seeds every exercise.

## The data

`python data/make_data.py` always writes the same files. It uses one seed (44) and only `random.Random(seed).random()`. Python 3.11 and 3.14 gave identical files.

| File | Rows | Columns |
| --- | --- | --- |
| `data/bookings_2020-01.csv` | 100 (ids 1 to 100) | `id`, `user_id` (1 to 40), `listing_id` (1 to 24), `created_at` (timestamp), `nights` (1 to 7), `amount` (two decimals) |
| `data/bookings_2020-02.csv` | 100 (ids 101 to 200) | same |
| `data/bookings_2020-03.csv` | 100 (ids 201 to 300) | same |

Within a file the rows are in the order of `created_at`. The files are copied into three seeds: `load_on_a_network` (January, as bookings.csv), `upload_the_data` and `final_lake` (all three). Copy them again if you change the generator.

The small tables typed into other exercises (three rows in `warehouse_volume`, one row in `reference_resources`) stand on their own.

Fixed values from the shipped states:

| Seed | Value |
| --- | --- |
| `inspect_state` | random_pet.lake is `homestay-up-bream`, the port is 5519, five resources |
| `rename_with_moved` | the bucket name is `homestay-lake-pretty-liger` |
| `move_into_a_module` | the bucket name is `homestay-lake-tolerant-muskrat` |
| `move_state_to_s3` | the lake name is `homestay-lake-organic-joey` |
| `forget_with_removed` | two files, both also in `seed/forget_with_removed/lake/` |

If you make a state again, the random names change. Then change `curriculum.yaml` and this table too.

`seed/read_a_plan/plan.txt` is the real output of `terraform plan -no-color` against LocalStack, not typed by hand.

## Verifier design

One class, `TerraformVerifier`, key `terraform`, in `verifier/terraform.py`. It is written and tested.

- It finds the item in `curriculum.yaml` and runs `terraform_checks.rules` in order. One rule gives one line on the screen: `name`, and a message when it fails. All rules run, also after a failure.
- It works in `playground/<id>/`. It never runs `init`, `apply` or `destroy` there and never takes the state lock (`-lock=false`).
- It removes every `TF_*` and `AWS_*` variable from its environment, so the learner's settings and real AWS keys cannot change a result.
- It needs no internet. It does need Docker for the rules marked below.
- `message:` on a rule replaces the general text when the learner needs to hear which step was missed. The technical reason follows in brackets.

| Rule type | Passes when | How |
| --- | --- | --- |
| `providers` | the folder uses these provider versions | `terraform version -json` |
| `fmt` | every file is formatted | `terraform fmt -check -recursive` |
| `validate` | the configuration is valid | `terraform validate` |
| `state_resource` | an address is in the state with these values, or is `absent` | `terraform show -json` |
| `state_addresses` | the state holds exactly these managed resources | same |
| `output` | an output is in the state with this value, or is sensitive | same |
| `clean_plan` | a plan has no changes to resources or outputs | `terraform plan -out`, then `terraform show -json` |
| `plan_with` | a plan with other variables gives these values, only these resources, these changes, or this error; `destroy: true` plans a destroy | same |
| `config_refers` | an argument uses a reference, not a typed-in value; with lists, one of the arguments uses one of the references | the `configuration` part of the plan JSON |
| `no_default` | a variable is declared and has no default | same |
| `previous_state` | the state before the last change held this resource, with another value for `differs` | `terraform.tfstate.backup` |
| `destroyed` | resources existed, and Terraform destroyed them all; not when they were deleted by hand first | `terraform.tfstate` and its backup, and how far their `serial` numbers are apart |
| `file` | a file (or folder) exists, has this text, matches, or is absent | |
| `answer` | a `key = value` line in answers.txt is right; the value is fixed or read from the learner's state | |
| `saved_plan` | a plan file holds exactly these actions | `terraform show -json FILE` |
| `tests_pass` | the learner's tests pass, and fail on every broken main.tf in the fixtures | `terraform test -json` |
| `docker_inspect` | a container has these properties | Docker |
| `docker_exec` | a command in a container prints this | Docker |
| `docker_logs` | the log of a container holds one text and lacks another | Docker |
| `http_get` | a page answers with this text | Docker |
| `aws` | LocalStack answers with these values | `docker exec tf-localstack awslocal ...` |
| `s3_keys` | a bucket holds these keys | same |
| `policy_allows` | a stored policy allows and refuses these action and resource pairs | same, then worked out in Python |

An expected value may be plain, `{json: value}` (the attribute is a JSON text; compare what it means, not its spaces) or `{contains: [...]}`. A list with one element counts as that element, because IAM accepts both. For the same reason, step `0` of a path into a single object is the object itself. `null` means that nothing is there.

`policy_allows` knows Effect, Action and Resource. It refuses a policy with conditions or NotAction, because it cannot judge one.

A check takes about 1 second with the local providers. With the AWS provider it took 4 to 18 seconds on a busy machine, and 49 seconds for `final_lake`, because each plan starts the provider again.

## Facts that are easy to get wrong

All of these were seen with the pinned versions.

- An apply without changes can still rewrite `terraform.tfstate.backup` when the docker provider is in use. So no check of a Docker exercise reads the backup.
- `terraform init` asks registry.terraform.io for versions even with a lock file and a full cache. Offline it fails. `plan`, `apply` and the checks do not need the internet with local providers.
- The plugin cache is used for each folder as a link. `.terraform/` stays small. The committed lock files hold checksums for macOS and Linux, arm64 and x86_64.
- The Docker provider does not follow `docker context`. `env.sh` sets `DOCKER_HOST`. Without it, the provider needs /var/run/docker.sock.
- `local_file` always replaces (`-/+`). It never updates in place. An S3 bucket's tags do.
- LocalStack 4.14.0 does not enforce IAM. A user without any policy could list all buckets. `iam simulate-custom-policy` is not implemented.
- LocalStack loses everything when its container stops or restarts. The state does not. Afterwards, plan wants to create the resources again, and apply repairs it.
- When LocalStack is not running, `terraform plan` on an existing bucket does not stop with an error. It takes a long time (about 60 seconds with 9 retries) and lists the bucket as to be created. For versioning, objects and `aws_caller_identity` it ends with `connection refused` errors. Tell learners to look at `docker compose ps` first.
- `aws_s3_bucket_lifecycle_configuration` takes 55 seconds to create on LocalStack. The course does not use it.
- `plan -generate-config-out` for an S3 bucket writes read-only arguments such as `arn`, and the plan then fails. The course writes the resource by hand.
- LocalStack turns the public access block on for every new bucket.
- A bucket with versioning and objects cannot be removed with `s3 rb --force`. `seed/final_lake/setup.sh` deletes the versions first.
- `terraform test` with an empty test file says "Success! 0 passed, 0 failed."
- postgres:18 keeps its data below /var/lib/postgresql. Older guides say /var/lib/postgresql/data.
- `terraform validate` can print the same error several times.
- A test run without `command = plan` applies for real. It can overwrite, and then delete, real local files.
- A saved plan goes stale when the state changes. A change made by hand does not make it stale.

## Tests

`tests/test_solutions.py` seeds each exercise into a temporary copy of the course and checks with the real command: the fresh folder fails; the folder fails after `init` and `apply` of the untouched scaffold; the solution exits with 0; the checks then pass. Its `VARIANTS` table holds the cases under "Also fails" and other correct answers, such as `each.key` in `upload_the_data`, trust policies written with `jsonencode` and lists, and one more `apply` at the end. Add a line there when you find another wrong or right answer. Exercises that need Docker have the marker `docker` and are skipped when Docker is not running.

`tests/test_course_files.py` needs neither Terraform nor Docker. It compares seeds, solutions, rule types, provider pins, the generated data and the built lesson pages.

The engine's `terraform-learn lint` checks paths, hints and quizzes. It wants every `exercise:` file to exist, and `playground/` is empty in a fresh clone. So CI seeds first, in its own job:

```bash
uv run terraform-learn reset --yes
uv run terraform-learn lint
```

## The items

In course order. For an exercise:

- **Edit** is the file that `exercise:` names. Its first comment block is the task, exactly as the learner reads it.
- **Given** lists the other files of `seed/<id>/`. Every folder also has `providers.tf` and `.terraform.lock.hcl` unless a note says otherwise.
- **Check** lists the rules of `curriculum.yaml` in order; the exact arguments are there.
- **Also fails** lists wrong solutions that were run and were caught.

### Stage 0 — Setup

Needs: Terraform.

#### `what_is_iac` (lesson): What is infrastructure as code?

**Goal.** Say what infrastructure as code gives a data team, and what Terraform does with a file.

**Outline.**

1. Setting up by hand: Linh asks how the lake was made, and nobody remembers (a bucket clicked together in 2019).
2. Infrastructure as code: a text file says what must exist. It can be reviewed, repeated and put back.
3. Declarative: you write the end result, Terraform works out the steps.
4. The four words of the course: provider, resource, plan, state (one sentence each).
5. What you will build: files, a local Postgres, a data lake on a pretend AWS. No cloud account and no bill.
6. Terraform and OpenTofu: Terraform's license since 1.6 is the Business Source License; OpenTofu is the open source fork with nearly the same language. The course is tested with Terraform only.

**Drawing.** Left: a person clicks buttons in a web console, with a question mark over the result. Right: main.tf, an arrow "plan, apply", and the same bucket twice, labelled dev and prod.

**Worked example.** A finished local_file block of six lines, read line by line. The learner writes nothing yet.

#### `install_tools` (lesson): Install the tools

**Goal.** Install Terraform, know when Docker is needed, and know how the two terminal tabs work together.

**Outline.**

1. Mac: `brew tap hashicorp/tap`, then `brew install hashicorp/tap/terraform`.
2. WSL: HashiCorp's apt repository (the exact commands are in README.md; tested on Ubuntu 24.04).
3. `terraform version` must say 1.11 or newer, and below 2.
4. Docker: not before Stage 4. The Docker course sets it up. The images need about 2.5 GB of free disk, the providers 1 GB.
5. Two tabs: tab 1 runs `terraform-learn`; tab 2 works in `playground/<id>/`.
6. `source ~/learn_terraform/env.sh` in every new second tab: what its three settings do (provider cache, no new-version notice, where Docker listens).
7. `x` rebuilds a playground folder. In Stages 4 to 9 it also removes that exercise's own containers or buckets.
8. `terraform init` needs the internet each time, even when the providers are cached: it asks registry.terraform.io for the list. Checks work offline. The first init writes the lock file.
9. `terraform fmt` lines up the spaces, before and after. The next exercise checks it.

**Drawing.** Two terminal tabs side by side: the course (l, v, n) and playground/first_file with init, plan, apply. An arrow from both to one box ".providers, shared".

**Worked example.** Open tab 2, source env.sh, run `terraform version`, with the real output.

#### `download_providers` (exercise): Download the providers

**Goal.** Declare four providers with exact versions and download them once into the shared cache.

**Edit** `playground/download_providers/main.tf`:

````hcl
# Exercise: Download the providers
#
# 1. In this file, add two more providers next to `local` and `random`:
#      docker   source "kreuzwerker/docker"   version "4.7.0"
#      aws      source "hashicorp/aws"        version "6.75.0"
# 2. In your second terminal tab:
#      source ~/learn_terraform/env.sh
#      cd ~/learn_terraform/playground/download_providers
#      terraform init
#    This downloads about 200 MB, once. Later exercises reuse the files.
# 3. terraform fmt           It lines up the spaces in this file. The check asks for it.
# 4. In the course tab, type v and press Enter.

terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
    # TODO: docker
    # TODO: aws
  }
}
````

**Given.** Nothing else. No providers.tf and no lock file.

**Solution.** Two more entries in required_providers, then `terraform init`. Run: `tests/solutions/download_providers.sh`.

**Check.** four providers, the right versions (`providers`); the providers are in the shared cache (`file`); formatted with terraform fmt (`fmt`).

**Untouched scaffold fails:** without init there is no provider list; after init only local and random are there.

**Hints.**

1. Look at the entry for `random` inside `required_providers`. A new provider needs the same parts: a name, a source and a version.
2. The name on the left is the short name, `docker` or `aws`. The source is a text with a slash in it. Save the file before you run `terraform init`. If you ran init in a tab without `source ~/learn_terraform/env.sh`, the cache stays empty: source it, delete the folder `.terraform` in the exercise folder, and run init again.
3. ```hcl
       docker = {
         source  = "kreuzwerker/docker"
         version = "4.7.0"
       }
       aws = {
         source  = "hashicorp/aws"
         version = "6.75.0"
       }
   ```

   Then, in the exercise folder, run:

   ```bash
   source ~/learn_terraform/env.sh
   rm -rf .terraform
   terraform init
   terraform fmt
   ```

   The `rm` line only matters if you ran init before without `env.sh`. It does no harm otherwise.

#### `hcl_syntax` (lesson): Reading and writing HCL

**Goal.** Read an HCL file: blocks, labels, arguments, strings and references.

**Outline.**

1. A block: type, labels, body. `resource "local_file" "readme" { ... }`: the first label is the type, the second is your own name for it.
2. Arguments: `name = value`. Text in double quotes, numbers and true/false without, lists in [ ], maps in { }.
3. References have no quotes: `local.owner`. Inside a text: `"${local.owner}"`.
4. Longer text: the `<<-EOT` heredoc.
5. All .tf files of one folder are read as one. File names do not matter, and neither does the order of blocks.
6. `terraform validate` finds mistakes; read the file name and the line. `terraform fmt` lines up the spaces.
7. Terraform may stop at the first kind of mistake: fix, run again. The same message can appear more than once.

**Drawing.** One resource block with four callouts: block type, resource type, your name, argument. The address local_file.readme is built from two of them, with a violet swipe.

**Worked example.** A file with a misspelled resource type, the real validate message ("Did you mean ..."), the fix, and `Success! The configuration is valid.`

#### `fix_the_hcl` (exercise): Fix the HCL

**Goal.** Use validate's messages to repair a file, and format it.

**Edit** `playground/fix_the_hcl/main.tf`:

````hcl
# Exercise: Fix the HCL
#
# This file has four mistakes. Terraform does not report them all at once.
# 1. terraform init          It stops at the first mistakes. Read the file name and line number.
# 2. Fix what it names, and run init again until it says "successfully initialized".
# 3. terraform validate      Fix the rest, until it says "Success!".
# 4. terraform fmt           It lines up the spaces for you.
# Keep the file name lake/README.md, the text and the owner as they are. Do not apply yet.

resource "local_files" "readme" {
  file_name = "lake/README.md"
  content = <<-EOT
    # Homestay data lake
    Owner: ${local.owner}
  EOT
}

local {
  owner = data-team
}
````

**Given.** Nothing else.

**Solution.** `local` becomes `locals`, `local_files` becomes `local_file`, `file_name` becomes `filename`, and data-team gets quotes. Then fmt. Run: `tests/solutions/fix_the_hcl.sh`.

**Check.** the configuration is valid (`validate`); formatted with terraform fmt (`fmt`); the plan makes the same file (`plan_with`).

**Untouched scaffold fails:** init refuses the file.

**Hints.**

1. Start with the message of `terraform init`. It names a line and asks "Did you mean ...?". Fix that, then run `terraform validate` and read again.
2. Two names are almost right: the block type at the bottom and the resource type at the top. One argument name has an extra underscore. One text has no quotes.
3. - `local {` is `locals {`
   - `"local_files"` is `"local_file"`
   - `file_name` is `filename`
   - `owner = data-team` is `owner = "data-team"`

   Then run `terraform validate` and `terraform fmt`.

**Quiz topics, Stage 0** (`quiz/stage0.yaml`):

- What "declarative" means
- Provider, resource, plan or state: which one is it?
- Why a clicked-together bucket is hard to repeat
- Which part of a block is the type and which is your name
- A reference in quotes: text or reference?
- What terraform fmt changes, and what validate checks
- What terraform init does
- Why the course sets a shared provider cache

### Stage 1 — Plan, apply, destroy

Needs: Terraform.

#### `plan_and_apply` (lesson): Write, plan, apply

**Goal.** Use the init, plan, apply cycle and read a plan's symbols.

**Outline.**

1. `terraform init` once for each folder: it links the providers. The first init of a folder writes `.terraform.lock.hcl`; the course folders ship one, so init reuses it.
2. `terraform plan` compares the code with what exists. It changes nothing.
3. `terraform apply` shows the plan again and waits for the word yes.
4. The symbols: `+` create, `~` update in place, `-` destroy, `-/+` destroy and then create.
5. The last line, "Plan: 1 to add, 0 to change, 0 to destroy.", is the first thing to read. A replacement counts as one add and one destroy.
6. `# forces replacement` marks the argument that cannot be changed in place. local_file always replaces; an S3 bucket's tags change in place, its name does not.
7. `(known after apply)`: a value that does not exist yet.

**Drawing.** Three boxes: your code, the state, the real world. Plan compares them and gives a list with + ~ - and -/+. Apply carries out the list.

**Worked example.** Create lake/hello.txt, then change its text and read the second plan: `-/+` and `forces replacement`.

#### `first_file` (exercise): Your first resource

**Goal.** Write a resource and take it through init, plan and apply.

**Edit** `playground/first_file/main.tf`:

````hcl
# Exercise: Your first resource
#
# 1. Below, write a resource of type "local_file" with the name "readme".
#      filename   "lake/README.md"
#      content    "Homestay data lake\n"
# 2. terraform init
# 3. terraform plan      Read it. It must say: 1 to add, 0 to change, 0 to destroy.
# 4. terraform apply     Type yes.
# 5. cat lake/README.md
````

**Given.** Nothing else.

**Solution.** One local_file block with filename and content. Run: `tests/solutions/first_file.sh`.

**Check.** local_file.readme (`state_resource`); the file is on disk (`file`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the file has no resource, so the state is empty.

**Hints.**

1. You need one block. It starts with the word `resource` and two labels in quotes: the type and the name.
2. Inside the block are two arguments, `filename` and `content`. In the content, `\n` is the line break at the end. Do not forget it.
3. ```hcl
   resource "local_file" "readme" {
     filename = "lake/README.md"
     content  = "Homestay data lake\n"
   }
   ```

   Then `terraform init` and `terraform apply`.

#### `change_a_file` (exercise): Change a resource

**Goal.** Change an existing resource and see that Terraform replaces it.

**Edit** `playground/change_a_file/main.tf`:

````hcl
# Exercise: Change a resource
#
# 1. terraform init, then terraform apply. This creates version 1 of the schema file.
# 2. Now add one more column at the end of the list below:
#      { name = "nights", type = "INTEGER" }
# 3. terraform plan      Find the line that says "forces replacement".
# 4. terraform apply     Then look at the file: cat lake/bookings.schema.json
# Apply version 1 before you edit. The check looks at the state before and after the change.

resource "local_file" "schema" {
  filename = "lake/bookings.schema.json"
  content = jsonencode([
    { name = "id", type = "INTEGER" },
    { name = "created_at", type = "TIMESTAMP" },
  ])
}
````

**Given.** Nothing else.

**Solution.** Apply, add the third column to the list, apply again. Run: `tests/solutions/change_a_file.sh`.

**Check.** version 1 was applied first (`previous_state`); version 2 is applied (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no backup state, and version 2 is missing.

**Also fails.** Writing version 2 before the first apply: there is no earlier state with another content.

**Hints.**

1. There are two applies in this exercise: one before you edit, and one after.
2. The new column is one more `{ ... },` line inside the square brackets, after `created_at`. If you edited too early, press `x` and start with the apply.
3. ```bash
   terraform init
   terraform apply
   ```

   Add this line after the `created_at` line, save, and run `terraform apply` again:

   ```hcl
       { name = "nights", type = "INTEGER" },
   ```

#### `read_a_plan` (exercise): Read a plan before you say yes

**Goal.** Find the dangerous lines of a plan before it is applied.

**Edit** `playground/read_a_plan/answers.txt`:

````text
# Exercise: Read a plan before you say yes
#
# Tuan wants to rename a bucket and sent you his plan for review. It is in plan.txt,
# in this folder. Read it with:  less plan.txt   (q leaves less)
# You run nothing in this exercise. Write each answer after the = sign.

# How many resources will Terraform change without replacing them? (a number)
changed_in_place =

# The address of the resource that is destroyed and not created again, such as aws_s3_bucket.logs
destroyed_for_good =

# The address of the bucket that is destroyed and created again, in the same form
replaced_bucket =

# The one argument of that bucket that forces the replacement. Only its name, such as tags
forced_by =

# Is it safe to apply this plan to a bucket full of data? (yes or no)
safe_to_apply =
````

**Given.** `plan.txt`. No providers.tf and no lock file.

**Solution.** 1, aws_s3_object.old_export, aws_s3_bucket.lake, bucket, no. Run: `tests/solutions/read_a_plan.sh`.

**Check.** answer: changed_in_place (`answer`); answer: destroyed_for_good (`answer`); answer: replaced_bucket (`answer`); answer: forced_by (`answer`); answer: safe_to_apply (`answer`).

**Untouched scaffold fails:** every answer is empty.

**Hints.**

1. Start at the last line, `Plan: 2 to add, 1 to change, 2 to destroy`. Then find the resource behind each number. A replacement counts twice: once as add and once as destroy.
2. Look at the lines that start with `#`. `must be replaced`, `will be updated in-place` and `will be destroyed` answer three questions. Search for `forces replacement` for the fourth.
3. The bucket `aws_s3_bucket.lake` gets a new name, and a bucket cannot be renamed: `bucket` forces the replacement. The logs bucket is changed in place. `aws_s3_object.old_export` is destroyed for good. A replaced bucket is destroyed first. With files in it, the apply fails, or deletes them if `force_destroy` is on. So the plan is not safe.

#### `dependencies` (lesson): How Terraform finds the order

**Goal.** Explain how a reference sets the order, and remove everything with destroy.

**Outline.**

1. An address: type.name, then the attribute: `local_file.bookings.filename`.
2. A reference does two things: it copies a value, and it says "make that one first".
3. The order of the blocks in the file does not matter. What does not depend on each other runs side by side.
4. `terraform graph` prints the arrows as text (learners do not need Graphviz).
5. `depends_on`: only for a dependency that no value shows. Rare.
6. `terraform destroy`: the same graph, backwards. `terraform plan -destroy` shows it first.
7. Delete with Terraform, not by hand: the state must know.

**Drawing.** listings.sha256 points to listings.csv. Numbers 1 and 2 for create. Below, the same picture with 1 and 2 swapped for destroy.

**Worked example.** listings.csv, a .sha256 file that refers to it and a note; the apply output shows the checksum file waiting for listings. A manifest would give away `reference_resources`.

#### `reference_resources` (exercise): Connect two resources

**Goal.** Replace typed-in values with references, so that Terraform knows the order.

**Edit** `playground/reference_resources/main.tf`:

````hcl
# Exercise: Connect two resources
#
# A manifest says which file was delivered, and its checksum. Today both values are typed in
# by hand, and the checksum is wrong.
# 1. In local_file.manifest, replace both values with references to local_file.bookings:
#      file     its filename
#      sha256   its content_sha256
# 2. terraform init, terraform plan. The manifest content shows "(known after apply)". Why?
# 3. terraform apply. Which file does Terraform create first?

resource "local_file" "manifest" {
  filename = "lake/manifest.json"
  content = jsonencode({
    file   = "lake/bookings.csv"
    sha256 = "0000000000000000"
  })
}

resource "local_file" "bookings" {
  filename = "lake/bookings.csv"
  content  = "id,user_id,listing_id,created_at\n44,5,2,2020-01-04\n"
}
````

**Given.** Nothing else.

**Solution.** file = local_file.bookings.filename and sha256 = local_file.bookings.content_sha256. Run: `tests/solutions/reference_resources.sh`.

**Check.** local_file.manifest content uses local_file.bookings.filename (`config_refers`); local_file.manifest content uses local_file.bookings.content_sha256 (`config_refers`); the manifest is applied (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the configuration holds plain texts and no reference.

**Also fails.** Typing in the right checksum by hand: the check looks for the reference.

**Hints.**

1. A reference is an address and an attribute, with dots between them and without quotes.
2. The address is `local_file.bookings`. The two attributes are in the task text. Remove the quotes together with the old values.
3. ```hcl
       file   = local_file.bookings.filename
       sha256 = local_file.bookings.content_sha256
   ```

#### `destroy_it` (exercise): Clean up

**Goal.** Remove everything that Terraform made, with Terraform.

**Edit** `playground/destroy_it/main.tf`:

````hcl
# Exercise: Clean up
#
# You do not edit this file. The configuration is finished.
# 1. terraform init, then terraform apply. Look at the two files in scratch/.
# 2. terraform plan -destroy      It lists what would go.
# 3. terraform destroy            Type yes.
# 4. ls scratch, and terraform state list. Both are empty now, or say that nothing is there.
# Do not delete the files by hand. The check reads in the state what Terraform did.

resource "local_file" "sample" {
  filename = "scratch/sample.csv"
  content  = "id\n1\n2\n3\n"
}

resource "local_file" "notes" {
  filename = "scratch/notes.txt"
  content  = "Checks ${local_file.sample.filename}\n"
}
````

**Given.** Nothing else.

**Solution.** init, apply, destroy. Run: `tests/solutions/destroy_it.sh`.

**Check.** created, then destroyed by Terraform (`destroyed`); scratch/sample.csv is gone (`file`).

**Untouched scaffold fails:** there is no state at all, which is not the same as an empty state.

**Also fails.** Deleting the files by hand: the state still lists them. Deleting one or both by hand and then `terraform destroy`: Terraform destroys fewer than two.

**Hints.**

1. Create the files first. Something that never existed cannot be destroyed.
2. The commands are `terraform apply` and then `terraform destroy`. Both ask for the word `yes`.
3. ```bash
   terraform init
   terraform apply
   terraform destroy
   ```

**Quiz topics, Stage 1** (`quiz/stage1.yaml`):

- What plan changes (nothing)
- The symbols + ~ - and -/+
- "1 to add, 1 to destroy": what one replacement looks like
- What "forces replacement" points at
- "(known after apply)"
- What decides the order: the file or the references
- What is destroyed first
- Deleting a file by hand, then plan

### Stage 2 — State

Needs: Terraform.

#### `what_is_state` (lesson): What the state is for

**Goal.** Say what the state file is for, look inside it safely, and know that it holds secrets.

**Outline.**

1. The state ties an address in your code to a real thing with an id.
2. Without it Terraform would not know that lake/README.md is its own file, and could not find what to delete.
3. `terraform state list`, `terraform state show ADDRESS`, `terraform show`.
4. terraform.tfstate is JSON. Read it, never edit it. terraform.tfstate.backup is the version before the last change.
5. Secrets: `sensitive = true` hides a value on the screen. The state file holds it as plain text.
6. So: never commit state to Git. .gitignore gets `*.tfstate*` and `.terraform/`. The lock file `.terraform.lock.hcl` does belong in Git.

**Drawing.** Three columns: code (local_file.todo), state (the address tied to its id), real world (out/todo.txt). Not random_pet.lake: its name is the `inspect_state` answer. The state is the string that ties the outer two.

**Worked example.** `terraform state list` and `state show` on a small state with a random_pet, with the real output.

#### `inspect_state` (exercise): Look inside the state

**Goal.** Answer questions about real resources from the state alone.

**Edit** `playground/inspect_state/answers.txt`:

````text
# Exercise: Look inside the state
#
# An built the resources in main.tf last month. The state file in this folder remembers them.
# 1. terraform init
# 2. terraform state list
# 3. terraform state show random_pet.lake       (and the same for the others)
# Do not run apply. Write each answer after the = sign.

# How many resources does the state hold? Count every line of `terraform state list`.
resources =

# The id of random_pet.lake
lake_id =

# The port that random_integer.warehouse_port picked
port =
````

**Given.** `lake/bronze/README.md`, `lake/gold/README.md`, `lake/silver/README.md`, `main.tf`, `terraform.tfstate`.

**Solution.** 5, homestay-up-bream, 5519. Run: `tests/solutions/inspect_state.sh`.

**Check.** answer: resources (`answer`); answer: lake_id (`answer`); answer: port (`answer`).

**Untouched scaffold fails:** every answer is empty.

**Hints.**

1. All three answers come from two commands: `terraform state list` and `terraform state show`.
2. A resource with `for_each` has one line for each copy, and every line counts. For the port, look at the attribute `result`.
3. ```bash
   terraform init
   terraform state list
   terraform state show random_pet.lake
   terraform state show random_integer.warehouse_port
   ```

   Count the lines of the list. Copy `id` from the first show and `result` from the second, without quotes.

#### `find_the_secret` (exercise): Find the secret

**Goal.** See that a sensitive value is still readable in the state file.

**Edit** `playground/find_the_secret/main.tf`:

````hcl
# Exercise: Find the secret
#
# 1. terraform init, then terraform plan. Terraform refuses: the output holds a secret.
# 2. Mark the output as sensitive, then terraform apply. The value is hidden on the screen.
# 3. Now open terraform.tfstate in your editor and search for "result".
#    Copy the password you find there into answers.txt.
# "Sensitive" hides a value from the screen. It does not hide it from the state file.

resource "random_password" "warehouse" {
  length  = 20
  special = false
}

output "warehouse_password" {
  value = random_password.warehouse.result
}
````

**Given.** `answers.txt`.

**Solution.** sensitive = true on the output, apply, copy `result` from terraform.tfstate. Run: `tests/solutions/find_the_secret.sh`.

**Check.** the output is sensitive (`output`); answer: password (`answer`).

**Untouched scaffold fails:** apply fails with "Output refers to sensitive values".

**Hints.**

1. Read the end of the error of `terraform plan`. It shows the missing line.
2. After the apply, open `terraform.tfstate` in your editor and search for `"result"`. The password is the 20 characters after it.
3. ```hcl
   output "warehouse_password" {
     value     = random_password.warehouse.result
     sensitive = true
   }
   ```

   Then `terraform apply`, and `grep '"result"' terraform.tfstate`. Copy the text between the quotes into `answers.txt`.

#### `refactoring` (lesson): Change the code, keep the resource

**Goal.** Rename a resource or stop managing it without destroying it.

**Outline.**

1. Terraform knows a resource by its address. A new name looks like: delete the old one, create a new one.
2. Why that hurts: a renamed warehouse is an empty warehouse.
3. `moved { from = ... to = ... }`: the plan says "has moved to", with 0 to add and 0 to destroy.
4. `removed { from = ... lifecycle { destroy = false } }`: Terraform forgets, the thing stays (Terraform 1.7 and newer).
5. The older commands `terraform state mv` and `terraform state rm` do the same at once, without a plan to review. Prefer the blocks.
6. When to delete the blocks again: when everyone who uses this code has applied them.

**Drawing.** Top: rename without moved, the old box crossed out and a new empty box. Bottom: with moved, the same box and only its label changes.

**Worked example.** Rename random_integer.port to random_integer.warehouse_port: the bad plan, then the plan with a moved block.

#### `rename_with_moved` (exercise): Rename without rebuilding

**Goal.** Rename a resource and keep the real thing.

**Edit** `playground/rename_with_moved/main.tf`:

````hcl
# Exercise: Rename without rebuilding
#
# random_pet.bucket made the name of the team's bucket. It is already in the state.
# The label "bucket" is confusing. Rename it to "lake_name", and keep the generated name.
# 1. terraform init
# 2. In this file, rename the resource to random_pet.lake_name. Fix the output too.
# 3. terraform plan. It wants to destroy one and create one: the team would get a new bucket name.
# 4. Add a moved block that says where the resource went, and plan again:
#      moved {
#        from = ...
#        to   = ...
#      }
#    Now the plan must say 0 to add, 0 to change, 0 to destroy.
# 5. terraform apply

resource "random_pet" "bucket" {
  prefix = "homestay-lake"
  length = 2
}

output "bucket_name" {
  value = random_pet.bucket.id
}
````

**Given.** `terraform.tfstate`.

**Solution.** Rename the block and the reference, add moved { from = random_pet.bucket, to = random_pet.lake_name }. Run: `tests/solutions/rename_with_moved.sh`.

**Check.** same bucket name, new address (`state_resource`); the old address is gone (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the state still has the old address.

**Also fails.** Renaming without a moved block: a new random name appears, and the id no longer matches.

**Hints.**

1. Without help, Terraform sees one resource that is gone and one that is new. A block tells it that both are the same.
2. The `moved` block stands on its own, outside the resource. `from` is the old address and `to` is the new one, both without quotes. If you already applied and lost the name, press `x`.
3. ```hcl
   moved {
     from = random_pet.bucket
     to   = random_pet.lake_name
   }
   ```

   The resource is now `resource "random_pet" "lake_name"`, and the output uses `random_pet.lake_name.id`.

#### `forget_with_removed` (exercise): Stop managing a file, but keep it

**Goal.** Take a resource out of the state and leave the real file alone.

**Edit** `playground/forget_with_removed/main.tf`:

````hcl
# Exercise: Stop managing a file, but keep it
#
# Hoa's team takes over lake/campaigns.csv. Terraform must forget the file and must not delete it.
# 1. terraform init
# 2. Delete the resource block local_file.campaigns and run terraform plan.
#    It wants to destroy the file. Do not apply that.
# 3. In its place, add a removed block:
#      removed {
#        from = ...
#        lifecycle {
#          destroy = false
#        }
#      }
# 4. terraform plan must now say that the resource "will no longer be managed by Terraform".
# 5. terraform apply, then check that the file is still there.

resource "local_file" "campaigns" {
  filename = "lake/campaigns.csv"
  content  = "campaign,clicks\nautumn,120\nwinter,310\n"
}

resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Homestay data lake\n"
}
````

**Given.** `lake/README.md`, `lake/campaigns.csv`, `terraform.tfstate`.

**Solution.** Replace the resource block by a removed block with destroy = false, then apply. Run: `tests/solutions/forget_with_removed.sh`.

**Check.** Terraform forgot the file (`state_resource`); the file is still there (`file`); the other file is still managed (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the state still holds local_file.campaigns.

**Also fails.** Deleting the block and applying: the file is gone.

**Hints.**

1. If you only delete the block, Terraform deletes the file. A `removed` block says what should happen instead.
2. `from` is the address `local_file.campaigns`, without quotes. The resource block and the `removed` block cannot both be there. If the file is already gone, press `x`.
3. ```hcl
   removed {
     from = local_file.campaigns
     lifecycle {
       destroy = false
     }
   }
   ```

   Put it in place of the block `resource "local_file" "campaigns"`, then plan and apply.

**Quiz topics, Stage 2** (`quiz/stage2.yaml`):

- What the state ties together
- state list and state show
- What sensitive = true does not do
- State, .terraform and the lock file: which belong in Git
- A rename without a moved block
- moved or removed: which for which case
- destroy = false in a removed block
- What terraform.tfstate.backup is

### Stage 3 — Variables and loops

Needs: Terraform.

#### `variables_and_outputs` (lesson): Inputs, locals and outputs

**Goal.** Give a configuration inputs, checked values, shared values and results.

**Outline.**

1. `variable`: name, type, description, default. Without a default it is required.
2. Ways to set one, the strongest last: default, `TF_VAR_name`, terraform.tfvars, `-var` on the command line. `-var-file=prod.tfvars` picks a file.
3. One code, one small file of values for each environment: dev.tfvars, prod.tfvars.
4. `validation`: a condition and an error_message. A bad value stops at the plan, not in production.
5. `locals`: a value you build once and use often.
6. `output`: a value for people and scripts. `terraform output`, `terraform output -raw name`.
7. Never put a password in a .tfvars file that goes into Git.

**Drawing.** A box main.tf. On the left, arrows in: default, tfvars, -var, with the winner in violet. On the right, one arrow out: output.

**Worked example.** A variable `city` with a validation, used in a file name, run twice with -var. Show the real "Invalid value for variable" text.

#### `input_variables` (exercise): Replace typed-in values with variables

**Goal.** Turn fixed values into inputs with types and a default.

**Edit** `playground/input_variables/main.tf`:

````hcl
# Exercise: Replace typed-in values with variables
#
# This works for dev only. Make it work for any environment.
# 1. Declare two variables in this file:
#      environment      type string, no default
#      retention_days   type number, default 30
# 2. Use them in the resource: in the file name, in "environment" and in "retention_days".
# 3. Create a new file terraform.tfvars next to this one with:  environment = "dev"
# 4. terraform init, then terraform apply. Terraform does not ask you for a value.
# 5. Try another value without changing a file:  terraform plan -var environment=prod

resource "local_file" "config" {
  filename = "lake/dev/config.json"
  content = jsonencode({
    environment    = "dev"
    retention_days = 30
  })
}
````

**Given.** Nothing else.

**Solution.** Two variable blocks, var.environment and var.retention_days in the resource, a one-line terraform.tfvars. Run: `tests/solutions/input_variables.sh`.

**Check.** environment has no default (`no_default`); works for prod (`plan_with`); retention_days can be set (`plan_with`); terraform.tfvars sets dev (`file`); dev is applied (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** a plan with -var environment=prod fails: the variable is not declared.

**Hints.**

1. You need three things: the declarations, the places where the values are used, and a value for the variable without a default.
2. Declare each one with a `variable` block. In a text you write `${var.environment}`. As a value on its own you write `var.environment`, without quotes. The values file must be named exactly `terraform.tfvars`.
3. ```hcl
   variable "environment" {
     type = string
   }

   variable "retention_days" {
     type    = number
     default = 30
   }
   ```

   The file name is `"lake/${var.environment}/config.json"`. In `jsonencode`: `environment = var.environment` and `retention_days = var.retention_days`. The file `terraform.tfvars` holds one line: `environment = "dev"`.

#### `validate_a_variable` (exercise): Refuse a bad value

**Goal.** Stop a wrong value at the plan.

**Edit** `playground/validate_a_variable/main.tf`:

````hcl
# Exercise: Refuse a bad value
#
# Someone ran this with environment = "prd" and retention_days = 0. Terraform accepted both.
# 1. Add a validation block to each variable. Each needs a condition and an error_message.
#      environment      only "dev", "staging" or "prod"
#      retention_days   from 1 to 365
# 2. terraform init
# 3. terraform plan -var environment=prd        must stop with your error message
#    terraform plan -var retention_days=0       must stop too
# 4. terraform apply                            with the defaults, must work

variable "environment" {
  type    = string
  default = "dev"
}

variable "retention_days" {
  type    = number
  default = 30
}

resource "local_file" "config" {
  filename = "lake/${var.environment}/config.json"
  content  = jsonencode({ retention_days = var.retention_days })
}
````

**Given.** Nothing else.

**Solution.** contains([...], var.environment) and a range check, each with an error_message. Run: `tests/solutions/validate_a_variable.sh`.

**Check.** refuses prd (`plan_with`); refuses 0 days (`plan_with`); refuses 366 days (`plan_with`); accepts staging and 365 days (`plan_with`); accepts prod and 1 day (`plan_with`); the defaults are applied (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the plan with prd succeeds.

**Also fails.** A range that ends at 364.

**Hints.**

1. Each `validation` block goes inside its `variable` block. The condition must be true for good values.
2. `contains(list, value)` is true when the value is in the list. For the range, join two comparisons with `&&`. Both 1 and 365 are allowed.
3. Inside `variable "environment"`:

   ```hcl
     validation {
       condition     = contains(["dev", "staging", "prod"], var.environment)
       error_message = "environment must be dev, staging or prod."
     }
   ```

   The condition inside `variable "retention_days"`, which also needs its own `error_message`:

   ```hcl
       condition     = var.retention_days >= 1 && var.retention_days <= 365
   ```

#### `locals_and_outputs` (exercise): One name, used everywhere

**Goal.** Build a value once and publish results.

**Edit** `playground/locals_and_outputs/main.tf`:

````hcl
# Exercise: One name, used everywhere
#
# The text "homestay-dev" is built three times. Build it once, and hand it to other people.
# 1. Add a locals block with  prefix = "homestay-${var.environment}"
# 2. Use local.prefix in both resources.
# 3. Add two outputs:
#      prefix          the local value
#      report_file     the filename of local_file.report
# 4. terraform init, terraform apply, then:  terraform output -raw report_file

variable "environment" {
  type    = string
  default = "dev"
}

resource "local_file" "report" {
  filename = "out/homestay-${var.environment}-report.csv"
  content  = "city,bookings\nHanoi,3\n"
}

resource "local_file" "log" {
  filename = "out/homestay-${var.environment}.log"
  content  = "created by homestay-${var.environment}\n"
}
````

**Given.** Nothing else.

**Solution.** locals { prefix = ... }, local.prefix in three places, two outputs. Run: `tests/solutions/locals_and_outputs.sh`.

**Check.** local_file.report filename uses local.prefix (`config_refers`); local_file.log filename uses local.prefix (`config_refers`); local_file.log content uses local.prefix (`config_refers`); output prefix (`output`); output report_file (`output`); outputs follow the variable (`plan_with`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no local value and no output.

**Hints.**

1. The block is called `locals`, with an s. You read a value from it with `local.`, without an s.
2. The prefix is used three times: in two file names and in one content. Each result you hand out needs an `output` block. The output `report_file` takes its value from the resource, not from a typed text.
3. ```hcl
   locals {
     prefix = "homestay-${var.environment}"
   }

   output "prefix" {
     value = local.prefix
   }

   output "report_file" {
     value = local_file.report.filename
   }
   ```

   The report's name is `"out/${local.prefix}-report.csv"`. Change the other two places in the same way.

#### `for_each` (lesson): for_each: one block, many resources

**Goal.** Make many similar resources from one block and a collection.

**Outline.**

1. Copy and paste is where typos start.
2. `for_each` takes a set of strings or a map. `each.key`, `each.value`.
3. The addresses: `local_file.layer["bronze"]`. Quote them in the shell: `terraform state show 'local_file.layer["bronze"]'`.
4. `count` numbers its copies [0], [1], [2]. Take one from the middle and the later ones shift. Use for_each for things with names.
5. `toset([...])` for a list typed in the code.
6. Data in a file: `yamldecode(file("tables.yaml"))`.
7. A for expression: list to map, with a filter: `{ for t in local.all : t.name => t if t.enabled }`.

**Drawing.** One block and a set {bronze, silver, gold}, three arrows, three files, each with its address. Beside it, count: [0] [1] [2] with one removed and the numbers sliding.

**Worked example.** City files for Hanoi, Hue and Da Nang from a set, then the same from a map with a region as the value.

#### `one_per_layer` (exercise): One block, many resources

**Goal.** Replace three copied blocks by one with for_each.

**Edit** `playground/one_per_layer/main.tf`:

````hcl
# Exercise: One block, many resources
#
# Three blocks do the same thing. Replace them with one block that uses for_each.
# 1. Declare a variable "layers", type set(string), default ["bronze", "silver", "gold"].
# 2. Write one resource local_file.layer with for_each = var.layers.
#    Each file is lake/<layer>/README.md with the text "Layer: <layer>" and a line break.
# 3. Delete the three old blocks.
# 4. terraform init, terraform apply, terraform state list

resource "local_file" "bronze" {
  filename = "lake/bronze/README.md"
  content  = "Layer: bronze\n"
}

resource "local_file" "silver" {
  filename = "lake/silver/README.md"
  content  = "Layer: silver\n"
}

resource "local_file" "gold" {
  filename = "lake/gold/README.md"
  content  = "Layer: gold\n"
}
````

**Given.** Nothing else.

**Solution.** variable layers as set(string), one local_file.layer with for_each = var.layers. Run: `tests/solutions/one_per_layer.sh`.

**Check.** three files from one block (`state_addresses`); the gold file is right (`state_resource`); a fourth layer needs no new code (`plan_with`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the state holds three separate addresses.

**Also fails.** Count: the addresses are layer[0], layer[1], layer[2].

**Hints.**

1. You need one block. The only thing that differs between the copies is the name of the layer.
2. `for_each = var.layers` goes first inside the resource. In the two texts, `${each.key}` stands for the layer.
3. ```hcl
   variable "layers" {
     type    = set(string)
     default = ["bronze", "silver", "gold"]
   }

   resource "local_file" "layer" {
     for_each = var.layers

     filename = "lake/${each.key}/README.md"
     content  = "Layer: ${each.key}\n"
   }
   ```

#### `tables_from_yaml` (exercise): Build resources from a YAML file

**Goal.** Drive resources from a data file that other people edit.

**Edit** `playground/tables_from_yaml/main.tf`:

````hcl
# Exercise: Build resources from a YAML file
#
# tables.yaml lists the tables. Write one schema file for each table that is enabled.
# 1. Complete the local value "tables": a map from the table name to the table,
#    only for tables with enabled: true. Shape:  { for t in LIST : KEY => VALUE if CONDITION }
# 2. Write one resource local_file.table with for_each = local.tables:
#      filename   lake/<layer>/<name>.json
#      content    jsonencode of an object with  name  and  columns
# 3. terraform init, terraform apply, terraform state list
# Leave var.tables_file as it is. The check also runs your code with another YAML file.

variable "tables_file" {
  type    = string
  default = "tables.yaml"
}

locals {
  all_tables = yamldecode(file(var.tables_file))
  tables     = {} # TODO
}
````

**Given.** `tables.yaml`.

**Solution.** { for t in local.all_tables : t.name => t if t.enabled } and one local_file.table. Run: `tests/solutions/tables_from_yaml.sh`.

**Check.** three enabled tables (`state_addresses`); the daily_revenue file is right (`state_resource`); works with another YAML file (`plan_with`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** local.tables is empty.

**Hints.**

1. First look at the data. Run `terraform init`, then `terraform console`. Type `local.all_tables`, and leave with `exit`.
2. A for expression that builds a map has four parts: the list to read, the key, the value and the condition. Here you read `local.all_tables`, the key is the table's name and the value is the whole table. In the resource, `each.value` is one table.
3. ```hcl
     tables = { for t in local.all_tables : t.name => t if t.enabled }
   ```

   ```hcl
   resource "local_file" "table" {
     for_each = local.tables

     filename = "lake/${each.value.layer}/${each.key}.json"
     content = jsonencode({
       name    = each.value.name
       columns = each.value.columns
     })
   }
   ```

**Quiz topics, Stage 3** (`quiz/stage3.yaml`):

- A variable without a default
- Which value wins: default, tfvars or -var
- Reading a validation condition
- locals or variable
- The address of one for_each copy
- count and a removed middle element
- What a for expression with if returns
- Where an output shows up

### Stage 4 — Docker: a local warehouse

Needs: Terraform and Docker.

#### `docker_provider` (lesson): Containers as resources

**Goal.** Describe images, containers, volumes and networks as resources.

**Outline.**

1. The docker provider talks to the Docker on your computer. `source env.sh` tells it where that is.
2. `docker_image` with `keep_locally = true`: destroy leaves the image for the next exercise.
3. `docker_container`: name, image, ports, env, upload.
4. Nearly every change to a container replaces it. So data must live somewhere else: `docker_volume`.
5. The postgres:18 image keeps its data under /var/lib/postgresql, not /var/lib/postgresql/data as older versions did. Mount the volume there.
6. `docker_network`: containers find each other by name.
7. `wait = true` with a healthcheck: apply goes on when the database answers. Without a healthcheck, `wait = true` is an error. postgres:18 exits with an error when a volume is mounted on `/var/lib/postgresql/data`: mount `/var/lib/postgresql`.
8. `terraform apply -replace=ADDRESS`: make it again on purpose.
9. Honest note: for a few containers on one laptop, docker compose is simpler. Here Docker is the cheap place to practise.

**Drawing.** Terraform on top of three resources: the container (dashed, "replaced often") mounted on a volume (solid, "stays"), and a second container that reaches the first through the network by name.

**Worked example.** An nginx container with one port, the plan, and then a changed port that forces a replacement.

#### `first_container` (exercise): Run a container with Terraform

**Goal.** Run and publish a container as a resource.

**Edit** `playground/first_container/main.tf`:

````hcl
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
````

**Given.** `setup.sh`.

**Solution.** docker_image.nginx and docker_container.docs with ports and upload. Run: `tests/solutions/first_container.sh`.

**Check.** docker_container.docs image uses docker_image.nginx.image_id (`config_refers`); tf-docs is running (`docker_inspect`); port 8088 is open only on this computer (`docker_inspect`); the page answers on port 8088 (`http_get`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no container.

**Hints.**

1. You need two resources: the image, and the container that uses it. The container's `image` is a reference, not a text.
2. The types are `docker_image` and `docker_container`. `ports` and `upload` are blocks inside the container: no equals sign, only braces. If port 8088 is taken, find the other program with `lsof -i :8088`.
3. ```hcl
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

#### `warehouse_volume` (exercise): Keep the data when the container goes

**Goal.** Keep a database's data outside its container, and prove it.

**Edit** `playground/warehouse_volume/main.tf`:

````hcl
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
````

**Given.** `bookings.sql`, `setup.sh`.

**Solution.** docker_volume.data and a volumes block, apply, load, apply -replace. Run: `tests/solutions/warehouse_volume.sh`.

**Check.** docker_container.warehouse volumes uses docker_volume.data.name (`config_refers`); the volume is mounted (`docker_inspect`); the three bookings are there (`docker_exec`); a new container found the old data (`docker_logs`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the container uses an unnamed volume and has no table.

**Also fails.** Not replacing the container: its log shows that it made a new database, not that it found one. The old path /var/lib/postgresql/data: the container stops, and apply gives up after a minute.

**Hints.**

1. The volume is a resource of its own. The container only says where to mount it.
2. Add a `docker_volume`, and a `volumes` block inside the container that refers to the volume's name. Load the data after the apply, and replace the container after the load.
3. ```hcl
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

#### `load_on_a_network` (exercise): Two containers on one network

**Goal.** Let one container reach another by name.

**Edit** `playground/load_on_a_network/main.tf`:

````hcl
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
````

**Given.** `bookings.csv`, `load.sql`, `setup.sh`.

**Solution.** docker_network.data, a networks_advanced block in both containers, and the warehouse's name in the loader's command. Run: `tests/solutions/load_on_a_network.sh`.

**Check.** docker_container.warehouse networks_advanced uses docker_network.data.name (`config_refers`); docker_container.loader networks_advanced uses docker_network.data.name (`config_refers`); docker_container.loader command uses docker_container.warehouse.name (`config_refers`); the loader finished without an error (`docker_inspect`); 100 bookings are loaded (`docker_exec`).

**Untouched scaffold fails:** the loader stops with exit code 2: it cannot find the host CHANGE_ME.

**Hints.**

1. On a shared network, a container's name is also its host name. The loader has a made-up host name in its `command`.
2. There are three edits: a `docker_network` resource, the same `networks_advanced` block in both containers, and one reference in the `command` list. The reference has no quotes, although the words around it have them.
3. ```hcl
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

#### `lifecycle` (lesson): Lifecycle rules

**Goal.** Use lifecycle rules to protect a resource or to accept changes made elsewhere.

**Outline.**

1. Terraform does what the code says, also when the code is wrong.
2. `prevent_destroy = true`: every plan that would destroy the resource stops with an error.
3. What it does not do: when you delete the whole block, the rule is gone too.
4. `ignore_changes = [labels]`: somebody else owns this argument. Terraform sets it once, at the start.
5. Keep the list short. `all` hides real drift.
6. `create_before_destroy = true`: the new one first, then the old one goes. It fails when both need the same name or port.

**Drawing.** Two volumes with an eraser coming near. One has a padlock, prevent_destroy. Below, a container whose label is held by another person's hand, ignore_changes.

**Worked example.** A volume with prevent_destroy, and the real error of `terraform destroy`.

#### `protect_the_data` (exercise): Make a mistake impossible

**Goal.** Protect a volume and hand one argument to another team.

**Edit** `playground/protect_the_data/main.tf`:

````hcl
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
````

**Given.** `setup.sh`.

**Solution.** lifecycle { prevent_destroy = true } on the volume and lifecycle { ignore_changes = [labels] } on the container. Run: `tests/solutions/protect_the_data.sh`.

**Check.** the volume exists (`state_resource`); destroy is refused (`plan_with`); a changed label is ignored (`plan_with`); other changes still count (`plan_with`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** a destroy plan succeeds.

**Also fails.** Ignore_changes = all: the check also changes the password, and that must still show up in the plan.

**Hints.**

1. Both rules go in a `lifecycle` block, each inside its own resource. Decide which resource holds the data.
2. `prevent_destroy` belongs to the thing that holds the data. `ignore_changes` belongs to the container and takes a list of argument names, without quotes.
3. In the volume:

   ```hcl
     lifecycle {
       prevent_destroy = true
     }
   ```

   In the container:

   ```hcl
     lifecycle {
       ignore_changes = [labels]
     }
   ```

   Then run `terraform init` and `terraform apply`.

**Quiz topics, Stage 4** (`quiz/stage4.yaml`):

- What keep_locally does
- Changing a container's env: update or replace
- Where data survives a replacement
- How one container finds another
- What wait = true waits for
- What prevent_destroy does, and its gap
- The danger of ignore_changes = all
- terraform apply -replace

### Stage 5 — Modules

Needs: Terraform.

#### `modules` (lesson): Modules: your own building blocks

**Goal.** Call a module, write one, and move existing resources into it.

**Outline.**

1. Every folder with .tf files is a module. The one where you run Terraform is the root module.
2. A call: `module "bookings" { source = "./modules/dataset" ... }`. Arguments are its variables.
3. Only outputs come out: `module.bookings.path`.
4. Run `terraform init` again after you add a module.
5. Addresses: `module.bookings.local_file.readme`. A relative file path is still relative to the folder where you run Terraform; `path.module` is the module's own folder.
6. The child module names the provider only when it needs another source or version. Here the root pins them.
7. `join("", list)` glues a list of texts into one text; `write_a_module` needs it. Write one when you copy the same three resources for the second time. One module for one resource is only extra work.
8. Modules from the registry: pin the version. Move existing resources in with moved blocks.

**Drawing.** A small machine named dataset: slots name, owner, layer on the left, a path out on the right. The root module uses the machine twice.

**Worked example.** A module `greeting` with one variable, one file and one output, called with for_each.

#### `call_a_module` (exercise): Use a module twice

**Goal.** Use a finished module two times with different inputs.

**Edit** `playground/call_a_module/main.tf`:

````hcl
# Exercise: Use a module twice
#
# modules/dataset makes the folder of one dataset. Read modules/dataset/main.tf first:
# its variables are the inputs, its output is what you get back.
# 1. Call the module two times:
#      module "bookings"        name "bookings",        owner "An"          (keep the default layer)
#      module "daily_revenue"   name "daily_revenue",   owner "Tuan", layer "gold"
#    The source is "./modules/dataset".
# 2. Add an output "paths": a list with the path of both modules, bookings first.
# 3. terraform init      Run it again after you add a module.
# 4. terraform apply, terraform state list
````

**Given.** `modules/dataset/main.tf`.

**Solution.** Two module blocks and an output with a list of two references. Run: `tests/solutions/call_a_module.sh`.

**Check.** two datasets from one module (`state_addresses`); output paths (`output`); the owner is passed on (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no module in the state.

**Hints.**

1. A module call looks like a resource with one label. It always needs `source`. Read the `variable` and `output` blocks in `modules/dataset/main.tf`.
2. The arguments have the names of the module's variables. `layer` has a default, so the first call leaves it out. An output of a module is `module.NAME.OUTPUT`.
3. ```
   module "bookings" {
     source = "./modules/dataset"
     name   = "bookings"
     owner  = "An"
   }

   output "paths" {
     value = [module.bookings.path, module.daily_revenue.path]
   }
   ```

   Write the second module, `daily_revenue`, the same way, with `owner = "Tuan"` and `layer = "gold"`. Then run `terraform init` again and `terraform apply`.

#### `write_a_module` (exercise): Write your own module

**Goal.** Write a module that fits a call that already exists.

**Edit** `playground/write_a_module/modules/table_doc/main.tf`:

````hcl
# The steps are in ../../main.tf. Write the variables, the resource and the output here.
````

**Given.** `main.tf`.

**Solution.** Two variables, one local_file and one output in modules/table_doc/main.tf. Run: `tests/solutions/write_a_module.sh`.

**Check.** one doc for each table (`state_addresses`); the bookings doc is right (`state_resource`); output files (`output`); works for another table (`plan_with`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** init fails: the module has no argument named table.

**Hints.**

1. Read the `module "docs"` block and the `output "files"` block in the outer `main.tf`. They tell you the names of the variables and of the output.
2. Build the text in two steps: a title line, and one line for each column. `[for c in var.columns : "- ${c}\n"]` gives a list, and `join("", list)` makes one text.
3. `join` accepts more than one list and glues them all, so the title can be a list with one element.

   ```
   resource "local_file" "doc" {
     filename = "docs/${var.table}.md"
     content  = join("", ["# ${var.table}\n"], [for c in var.columns : "- ${c}\n"])
   }

   output "file" {
     value = local_file.doc.filename
   }
   ```

   Add `variable "table"` with type `string` and `variable "columns"` with type `list(string)`. All of this goes in `modules/table_doc/main.tf`.

#### `move_into_a_module` (exercise): Move resources into a module

**Goal.** Move live resources into a module without a rebuild.

**Edit** `playground/move_into_a_module/main.tf`:

````hcl
# Exercise: Move resources into a module
#
# The two resources below exist already: look at the state. The same code now lives in
# modules/lake. Switch to the module, and keep the bucket name that everybody uses.
# 1. Replace both resource blocks with  module "lake"  (source "./modules/lake", company "homestay").
# 2. Point the output at the module.
# 3. Add two moved blocks. An address inside a module starts with module.lake.
# 4. terraform init, then terraform plan. It must say 0 to add, 0 to change, 0 to destroy.
# 5. terraform apply

resource "random_pet" "name" {
  prefix = "homestay-lake"
  length = 2
}

resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Bucket: ${random_pet.name.id}\n"
}

output "bucket_name" {
  value = random_pet.name.id
}
````

**Given.** `lake/README.md`, `modules/lake/main.tf`, `terraform.tfstate`.

**Solution.** One module call, two moved blocks, output from module.lake.bucket_name. Run: `tests/solutions/move_into_a_module.sh`.

**Check.** same bucket name, now in the module (`state_resource`); only the module's resources are left (`state_addresses`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the state holds the two root addresses.

**Hints.**

1. You know the `moved` block from Stage 2. Only the new address is different. Run `terraform state list` to see the old addresses.
2. The new addresses are `module.lake.random_pet.name` and `module.lake.local_file.readme`. If the plan wants to create something, one of the two blocks is missing.
3. ```
   module "lake" {
     source  = "./modules/lake"
     company = "homestay"
   }

   moved {
     from = random_pet.name
     to   = module.lake.random_pet.name
   }

   moved {
     from = local_file.readme
     to   = module.lake.local_file.readme
   }
   ```

   Delete both `resource` blocks. The output value is `module.lake.bucket_name`. Run `terraform init`, then `terraform plan`.

**Quiz topics, Stage 5** (`quiz/stage5.yaml`):

- What the root module is
- How a value gets into a module, and out of it
- When to run init again
- The address of a resource in a module
- Moving a resource into a module
- When not to write a module

### Stage 6 — A data lake on LocalStack

Needs: Terraform, Docker and LocalStack.

#### `localstack` (lesson): A pretend AWS on your computer

**Goal.** Run a pretend AWS, connect the provider to it, and know its limits.

**Outline.**

1. An S3 bucket is a named place for files (objects). An object has a key, such as bronze/bookings/bookings_2020-01.csv. Folders are only a way to read keys.
2. LocalStack answers like AWS, in one container, on port 4566.
3. The provider block, line by line: endpoints, the fake keys, s3_use_path_style, the skip lines. Safety: with fixed fake keys and local endpoints, this code cannot reach a real account, even if you have one.
4. `docker exec tf-localstack awslocal s3 ls`: the AWS command line, inside the container. Nothing to install.
5. It forgets everything when the container stops. Your state does not. Then plan wants to create it all again, and `terraform apply` puts it back.
6. The version is pinned to 4.14.0: newer images ask for an account and a token.
7. What to change for real AWS: remove the endpoints, the fake keys and the skip lines, and sign in. Then it can cost money.

**Drawing.** Terraform with two arrows: a solid one to a container "LocalStack :4566", a crossed-out one to a cloud "real AWS".

**Worked example.** The data source aws_caller_identity against LocalStack, with an output of its `.arn` (not `.account_id`, which is the next exercise).

#### `start_localstack` (exercise): Start a pretend AWS

**Goal.** Start LocalStack and connect the AWS provider to it.

**Edit** `playground/start_localstack/main.tf`:

````hcl
# Exercise: Start a pretend AWS
#
# 1. In your second tab:
#      source ~/learn_terraform/env.sh
#      docker compose -f ~/learn_terraform/setup/compose.yaml up -d
#      docker compose -f ~/learn_terraform/setup/compose.yaml ps
#    The first start downloads about 450 MB. Read the PORTS column: which port is open?
# 2. The three endpoints below point at the wrong port. Fix them.
# 3. Add an output "account_id" with data.aws_caller_identity.me.account_id.
# 4. terraform init, terraform apply. The account is 000000000000: not a real one.

terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  max_retries                 = 1

  endpoints {
    s3  = "http://localhost:9999"
    iam = "http://localhost:9999"
    sts = "http://localhost:9999"
  }
}

data "aws_caller_identity" "me" {}
````

**Given.** Nothing else. No providers.tf: the provider block is part of the exercise.

**Solution.** Port 4566 in three endpoints, one output. Run: `tests/solutions/start_localstack.sh`.

**Check.** LocalStack 4.14.0 is running (`docker_inspect`); no endpoint uses the wrong port (`file`); the account is LocalStack's (`output`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** nothing listens on port 9999, so reading the account fails.

**Hints.**

1. In the PORTS column of `docker compose ps`, look for the part with the arrow, `->`.
2. The number before the arrow is the port on your computer. It goes into all three endpoints. If the container is missing, read `docker logs tf-localstack`.
3. All three endpoints are `"http://localhost:4566"`. Then add:

   ```hcl
   output "account_id" {
     value = data.aws_caller_identity.me.account_id
   }
   ```

#### `first_bucket` (exercise): Your first bucket

**Goal.** Create a bucket with tags and publish its arn.

**Edit** `playground/first_bucket/main.tf`:

````hcl
# Exercise: Your first bucket
#
# providers.tf already points at LocalStack.
# 1. Write aws_s3_bucket.lake:
#      bucket   "homestay-lake-dev"
#      tags     team = "data", environment = "dev"
# 2. Add an output "bucket_arn" with the bucket's arn.
# 3. terraform init, terraform apply
# 4. Ask LocalStack itself:  docker exec tf-localstack awslocal s3 ls
````

**Given.** `setup.sh`.

**Solution.** aws_s3_bucket.lake with a tags map, and an output. Run: `tests/solutions/first_bucket.sh`.

**Check.** the bucket exists with its tags (`aws`); output bucket_arn (`output`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no bucket.

**Hints.**

1. The resource type is in the task: `aws_s3_bucket`. Tags are one argument that holds a map.
2. A map is written with braces and an equals sign: `tags = { ... }`. The arn is an attribute that AWS gives back.
3. ```hcl
   resource "aws_s3_bucket" "lake" {
     bucket = "homestay-lake-dev"

     tags = {
       team        = "data"
       environment = "dev"
     }
   }

   output "bucket_arn" {
     value = aws_s3_bucket.lake.arn
   }
   ```

#### `lake_settings` (lesson): Settings and files of a data lake

**Goal.** Turn on the safe settings of a bucket and upload files as resources.

**Outline.**

1. Settings are resources of their own: aws_s3_bucket_versioning, aws_s3_bucket_public_access_block.
2. Versioning: an overwritten or deleted object can come back. Old versions are stored, and paid for.
3. Public access block: four switches, all on. AWS turns them on for new buckets since 2023; written down, they stay on.
4. Layers as key prefixes: bronze, silver, gold.
5. `aws_s3_object` with `for_each = fileset("data", "*.csv")`.
6. `etag = filemd5(...)`: without it Terraform does not see that a file's content changed.
7. Terraform suits small, fixed files such as config and lookup tables. Daily data belongs to a pipeline.

**Drawing.** A bucket with three shelves, bronze, silver and gold. On the door: a lock, public access block. Behind bookings_2020-03.csv stands an older version.

**Worked example.** One small file uploaded with an etag, edited, and the plan that shows `~ update in-place`.

#### `secure_the_bucket` (exercise): Make the bucket safe

**Goal.** Turn on versioning and block public access.

**Edit** `playground/secure_the_bucket/main.tf`:

````hcl
# Exercise: Make the bucket safe
#
# A bucket's settings are resources of their own. Add two, and refer to aws_s3_bucket.lake.id:
# 1. aws_s3_bucket_versioning.lake: status "Enabled" inside a versioning_configuration block.
#    An overwritten file can then be brought back.
# 2. aws_s3_bucket_public_access_block.lake: set all four switches to true:
#      block_public_acls, block_public_policy, ignore_public_acls, restrict_public_buckets
# 3. terraform init, terraform apply
# 4. docker exec tf-localstack awslocal s3api get-bucket-versioning --bucket homestay-lake-secure

resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-secure"
}
````

**Given.** `setup.sh`.

**Solution.** Two resources that refer to aws_s3_bucket.lake.id. Run: `tests/solutions/secure_the_bucket.sh`.

**Check.** versioning is on (`aws`); public access is blocked (`aws`); aws_s3_bucket_versioning.lake bucket refers to aws_s3_bucket.lake (`config_refers`); aws_s3_bucket_public_access_block.lake bucket refers to aws_s3_bucket.lake (`config_refers`); both take `.id` or `.bucket`; nothing left to change (`clean_plan`).

**Untouched scaffold fails:** versioning is off, and the two resources are not in the code. (LocalStack reports the public access block as on for every new bucket, as AWS does, so that check alone would pass.)

**Hints.**

1. Both settings are resources of their own. Both start with `bucket = aws_s3_bucket.lake.id`.
2. Versioning has a block inside: `versioning_configuration { status = "Enabled" }`. The other resource has four arguments, all `true`.
3. ```hcl
   resource "aws_s3_bucket_versioning" "lake" {
     bucket = aws_s3_bucket.lake.id

     versioning_configuration {
       status = "Enabled"
     }
   }

   resource "aws_s3_bucket_public_access_block" "lake" {
     bucket = aws_s3_bucket.lake.id

     block_public_acls       = true
     block_public_policy     = true
     ignore_public_acls      = true
     restrict_public_buckets = true
   }
   ```

#### `upload_the_data` (exercise): Upload a folder of files

**Goal.** Upload many files with one resource and let Terraform notice changes.

**Edit** `playground/upload_the_data/main.tf`:

````hcl
# Exercise: Upload a folder of files
#
# data/ holds three monthly files and a note. Upload the CSV files, and only those.
# 1. Write one resource aws_s3_object.bookings:
#      for_each   fileset("data", "*.csv")
#      bucket     aws_s3_bucket.lake.id
#      key        "bronze/bookings/<file name>"
#      source     "data/<file name>"
#      etag       filemd5 of that same path
# 2. terraform init, terraform apply
# 3. Now add this line at the end of data/bookings_2020-03.csv, and save:
#      301,5,2,2020-03-31 23:00:00,1,26.00
# 4. terraform plan. The etag tells Terraform that one file changed. Then terraform apply.

resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-raw"
}
````

**Given.** `data/bookings_2020-01.csv`, `data/bookings_2020-02.csv`, `data/bookings_2020-03.csv`, `data/notes.txt`, `setup.sh`.

**Solution.** aws_s3_object.bookings with fileset and filemd5, apply, append one line, apply. Run: `tests/solutions/upload_the_data.sh`.

**Check.** the three CSV files, and only those (`s3_keys`); Terraform notices when a file changes (`config_refers`); the added line is in the bucket (`docker_exec`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the bucket is empty.

**Also fails.** No etag: the second apply does not upload the changed file. The rule on `etag` also catches this when the line was added before the first apply. Also `*` instead of `*.csv`: notes.txt is uploaded.

**Hints.**

1. `fileset` gives a set of file names, so `each.value` is one name such as `bookings_2020-01.csv`.
2. You need that name three times: in `key`, in `source` and in `filemd5(...)`. The last two have `data/` in front of it.
3. ```hcl
   resource "aws_s3_object" "bookings" {
     for_each = fileset("data", "*.csv")

     bucket = aws_s3_bucket.lake.id
     key    = "bronze/bookings/${each.value}"
     source = "data/${each.value}"
     etag   = filemd5("data/${each.value}")
   }
   ```

   Then apply, add the line to the March file, and apply again.

**Quiz topics, Stage 6** (`quiz/stage6.yaml`):

- What LocalStack is, and what it is not
- Which lines keep the code away from real AWS
- After a restart of LocalStack: what plan shows
- Bucket, key, prefix
- What versioning protects from
- Why an object needs an etag
- What fileset returns
- Changing a bucket's name or its tags

### Stage 7 — Who may do what: IAM

Needs: Terraform, Docker and LocalStack.

#### `iam_policies` (lesson): Roles, policies and least privilege

**Goal.** Read and write an IAM policy that gives only what a job needs.

**Outline.**

1. Who (principal), what (action), on what (resource), yes or no (effect).
2. `arn:aws:s3:::homestay-lake` is the bucket. `arn:aws:s3:::homestay-lake/gold/*` are the objects under gold/. ListBucket needs the first, GetObject the second.
3. `data "aws_iam_policy_document"` writes the JSON for you.
4. A policy says what is allowed. A role is a hat with policies on it. The trust policy says who may put on the hat.
5. Least privilege: start with nothing, add what the job needs. `s3:*` on `*` also means delete.
6. What is not allowed is refused. An explicit Deny always wins.
7. LocalStack's free version stores policies but does not enforce them: a user without rights can still read. The course checks the text of your policy.

**Drawing.** A person or a service puts on a hat (role); the trust policy is the doorman. On the hat hangs a card (policy) with two lines: list the bucket, read gold/*. The bronze shelf stays closed.

**Worked example.** A policy for a dashboard that reads one prefix, and the JSON that Terraform makes from it (`terraform console` or `terraform show`).

#### `read_only_policy` (exercise): Let analysts read, and nothing more

**Goal.** Write a policy with the right action on the right resource.

**Edit** `playground/read_only_policy/main.tf`:

````hcl
# Exercise: Let analysts read, and nothing more
#
# 1. Complete the policy document with two statements:
#      list the bucket     action "s3:ListBucket"   resource: the bucket itself
#      read the gold files  action "s3:GetObject"   resource: everything under gold/
#    Listing is a right on the bucket. Reading is a right on the objects.
# 2. Write aws_iam_policy.analysts: name "homestay-gold-read",
#    policy = the json of the document.
# 3. terraform init, terraform apply
# LocalStack stores policies, but its free version does not enforce them. Read yours with care.

locals {
  bucket_arn = "arn:aws:s3:::homestay-lake"
}

data "aws_iam_policy_document" "analysts" {
  # TODO: two statement blocks
}
````

**Given.** `setup.sh`.

**Solution.** ListBucket on the bucket arn, GetObject on arn/gold/*. Run: `tests/solutions/read_only_policy.sh`.

**Check.** lists the bucket and reads gold, nothing else (`policy_allows`); aws_iam_policy.analysts policy uses data.aws_iam_policy_document.analysts.json (`config_refers`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the policy does not exist.

**Also fails.** GetObject on `/*` (bronze becomes readable), GetObject on `silver/*` too, and GetObject on the bucket arn (nothing becomes readable). `s3:Get*` instead of `s3:GetObject`, `/gold*` instead of `/gold/*`, and a statement that writes to another layer.

**Hints.**

1. There are two different rights: seeing the file names, and reading a file. Look at the lesson's table of ARNs. Which one names the bucket, and which one names the files in it?
2. Write two `statement` blocks. `actions` and `resources` are both lists. The bucket is `local.bucket_arn`. The gold files are that text with `/gold/*` behind it. Then add an `aws_iam_policy` that takes `data.aws_iam_policy_document.analysts.json`.
3. Inside the `data` block:

   ```hcl
     statement {
       actions   = ["s3:ListBucket"]
       resources = [local.bucket_arn]
     }

     statement {
       actions   = ["s3:GetObject"]
       resources = ["${local.bucket_arn}/gold/*"]
     }
   ```

   Below it:

   ```hcl
   resource "aws_iam_policy" "analysts" {
     name   = "homestay-gold-read"
     policy = data.aws_iam_policy_document.analysts.json
   }
   ```

   Then `terraform init` and `terraform apply`.

#### `role_for_the_pipeline` (exercise): A role for the pipeline

**Goal.** Create a role, say who may take it, and attach a policy.

**Edit** `playground/role_for_the_pipeline/main.tf`:

````hcl
# Exercise: A role for the pipeline
#
# The policy is ready. Nobody can use it yet.
# 1. Complete the trust document: one statement with action "sts:AssumeRole" and a
#    principals block: type "Service", identifiers ["glue.amazonaws.com"].
#    It says who may take the role.
# 2. Write aws_iam_role.pipeline: name "homestay-pipeline",
#    assume_role_policy = the json of the trust document.
# 3. Write aws_iam_role_policy_attachment.pipeline: the role's name and the policy's arn.
# 4. terraform init, terraform apply

resource "aws_iam_policy" "write_silver" {
  name = "homestay-pipeline-write"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject"]
      Resource = ["arn:aws:s3:::homestay-lake/silver/*"]
    }]
  })
}

data "aws_iam_policy_document" "trust" {
  # TODO: one statement block
}
````

**Given.** `setup.sh`.

**Solution.** A trust statement with a Service principal, the role, the attachment. Run: `tests/solutions/role_for_the_pipeline.sh`.

**Check.** only Glue may take the role (`aws`); the policy is attached (`aws`); aws_iam_role_policy_attachment.pipeline policy_arn uses aws_iam_policy.write_silver.arn (`config_refers`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the role does not exist.

**Also fails.** A second trust statement that lets anyone take the role, and `effect = "Deny"`.

**Hints.**

1. You need three pieces: a trust document that says who may take the role, the role, and a line that hangs the ready policy on the role. The lesson's worked example has all three for another service.
2. The `principals` block goes inside the `statement` block of the trust document. The role takes `assume_role_policy`. `aws_iam_role_policy_attachment` needs the role's `name` and the policy's `arn`. Use references, not typed text.
3. Inside the `trust` document:

   ```hcl
     statement {
       actions = ["sts:AssumeRole"]

       principals {
         type        = "Service"
         identifiers = ["glue.amazonaws.com"]
       }
     }
   ```

   Below it:

   ```hcl
   resource "aws_iam_role" "pipeline" {
     name               = "homestay-pipeline"
     assume_role_policy = data.aws_iam_policy_document.trust.json
   }

   resource "aws_iam_role_policy_attachment" "pipeline" {
     role       = aws_iam_role.pipeline.name
     policy_arn = aws_iam_policy.write_silver.arn
   }
   ```

   Then `terraform init` and `terraform apply`.

#### `tighten_a_policy` (exercise): Tighten a policy

**Goal.** Reduce a policy to what the job needs.

**Edit** `playground/tighten_a_policy/main.tf`:

````hcl
# Exercise: Tighten a policy
#
# Someone wrote "*" twice to make an error go away. The loader can now delete the whole lake.
# Its real job: list the bucket, read files under bronze/, write files under silver/.
# 1. Replace the one statement with statements that allow exactly that job:
#      s3:ListBucket on the bucket, s3:GetObject on bronze/, s3:PutObject on silver/
# 2. terraform init, terraform apply

locals {
  bucket_arn = "arn:aws:s3:::homestay-lake"
}

data "aws_iam_policy_document" "loader" {
  statement {
    actions   = ["s3:*"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "loader" {
  name   = "homestay-loader"
  policy = data.aws_iam_policy_document.loader.json
}
````

**Given.** `setup.sh`.

**Solution.** Three statements: list the bucket, get bronze/*, put silver/*. Run: `tests/solutions/tighten_a_policy.sh`.

**Check.** exactly the loader's job (`policy_allows`); nothing left to change (`clean_plan`).

**Also fails.** Reading `silver/` as well as `bronze/`, writing `gold/` as well as `silver/`, and `s3:Put*` instead of `s3:PutObject`.

**Untouched scaffold fails:** the policy allows deleting.

**Hints.**

1. Write the job down first, in plain words: what does the loader do, and where? Each of those is one action on one place. Nothing else belongs in the policy.
2. Use three `statement` blocks. If two actions share a statement, each of them works on every resource of that statement: reading `silver/` or writing `bronze/` would then be allowed too. Listing needs the bucket ARN. Reading and writing need object ARNs.
3. Replace the old statement with these:

   ```hcl
     statement {
       actions   = ["s3:ListBucket"]
       resources = [local.bucket_arn]
     }

     statement {
       actions   = ["s3:GetObject"]
       resources = ["${local.bucket_arn}/bronze/*"]
     }

     statement {
       actions   = ["s3:PutObject"]
       resources = ["${local.bucket_arn}/silver/*"]
     }
   ```

   Then `terraform init` and `terraform apply`.

**Quiz topics, Stage 7** (`quiz/stage7.yaml`):

- Bucket arn or object arn for a given action
- Policy, role, trust policy
- What s3:* on * allows
- Allow and Deny on the same action
- Two actions and two resources in one statement
- Why the course reads the policy instead of testing access
- What the attachment does

### Stage 8 — Shared state, import and drift

Needs: Terraform, Docker and LocalStack.

#### `remote_state` (lesson): State for a team

**Goal.** Say why a team keeps the state in a shared place, and how the lock works.

**Outline.**

1. Two people, two laptops, two state files: the second apply knows nothing of the first.
2. A backend is where the state lives. The default is local; here it is an S3 bucket.
3. The `backend "s3"` block cannot use variables. Local or secret parts go in a file: `terraform init -backend-config=FILE`.
4. `use_lockfile = true`: while `plan` or `apply` runs there is a .tflock object. A second person gets "Error acquiring the state lock" with the name of the first.
5. Older guides use a DynamoDB table for the lock. use_lockfile needs Terraform 1.11 or newer to be a stable feature.
6. `terraform force-unlock ID`: only when you are sure that nobody is working.
7. The bucket for the state comes first and is made outside this configuration. Turn on versioning for it.
8. Reading another team's outputs: the `terraform_remote_state` data source (shown, not practised).

**Drawing.** Linh and An at two laptops, one bucket with terraform.tfstate between them. An holds the key, the .tflock. Linh waits.

**Worked example.** The real lock error text, with Who: priya@laptop, read line by line.

#### `move_state_to_s3` (exercise): Share the state

**Goal.** Move a local state to an S3 backend with a lock.

**Edit** `playground/move_state_to_s3/main.tf`:

````hcl
# Exercise: Share the state
#
# The state of this lake sits in one file on one laptop. Move it to a bucket.
# 1. Make the bucket for it (Terraform cannot keep its state in a bucket it has yet to make):
#      docker exec tf-localstack awslocal s3 mb s3://homestay-tfstate
# 2. Below, inside a terraform block, write a backend "s3" block:
#      bucket         "homestay-tfstate"
#      key            "lake/terraform.tfstate"
#      region         "us-east-1"
#      use_lockfile   true
# 3. terraform init -backend-config=localstack.hcl
#    Terraform asks if it should copy the state. Type yes.
# 4. terraform state list still works. terraform.tfstate in this folder is empty now.

resource "random_pet" "lake" {
  prefix = "homestay-lake"
  length = 2
}
````

**Given.** `localstack.hcl`, `setup.sh`, `terraform.tfstate`.

**Solution.** The bucket, a backend block, init -backend-config=localstack.hcl, yes. Run: `tests/solutions/move_state_to_s3.sh`.

**Check.** the backend is s3 with a lock file (`file`); the state is in the bucket (`s3_keys`); the same lake name as before (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no backend and no bucket.

**Also fails.** Leaving out use_lockfile.

**Hints.**

1. Read the four steps at the top of `main.tf` in order. A backend is set inside a `terraform` block. `main.tf` may have its own `terraform` block next to the one in `providers.tf`. The lesson page shows the shape.
2. Make the bucket first. Then write a `backend "s3"` block with the four arguments from step 2. Everything that belongs to LocalStack is already in `localstack.hcl`, so pass that file to `terraform init` with `-backend-config`. Answer `yes` when it asks to copy the state. If it asks you to choose between `-migrate-state` and `-reconfigure`, choose `-migrate-state`: it keeps the state.
3. ```
   terraform {
     backend "s3" {
       bucket       = "homestay-tfstate"
       key          = "lake/terraform.tfstate"
       region       = "us-east-1"
       use_lockfile = true
     }
   }
   ```

   ```bash
   docker exec tf-localstack awslocal s3 mb s3://homestay-tfstate
   terraform init -backend-config=localstack.hcl
   ```

   Type `yes` at the question.

#### `import_and_drift` (lesson): When reality and code disagree

**Goal.** Bring an existing thing under Terraform, and decide what to do with a change made by hand.

**Outline.**

1. Three situations: in the code but not real; real but not in the code; both, but different.
2. Import: an `import` block with `to` and `id`, and a resource block. Repeat plan until it says 0 to change.
3. `terraform plan -generate-config-out=FILE` can write the resource for you. Its result needs editing: for a bucket on this setup it writes arguments that Terraform then refuses. Here you write it by hand.
4. Drift: somebody changed the real thing. `terraform plan -refresh-only` shows only that.
5. Then a decision. Wrong change: apply, and the code wins. Right change: write it into the code.
6. `terraform apply -refresh-only` writes the new facts into the state and changes nothing real. After you edit the code to match drift, the plan says `No changes`, but the state stays old until this command.
7. Find drift early: run a plan every day in CI. `terraform plan -detailed-exitcode` ends with 2 when there is something to change.

**Drawing.** A road that splits after "plan shows drift": left "the code is right: apply", right "reality is right: edit the code". Both ends say "No changes".

**Worked example.** A bucket tag changed by hand: refresh-only output, then the normal plan with the arrow the other way round.

#### `import_a_bucket` (exercise): Adopt a bucket that already exists

**Goal.** Bring an existing bucket under Terraform without changing it.

**Edit** `playground/import_a_bucket/main.tf`:

````hcl
# Exercise: Adopt a bucket that already exists
#
# 1. bash make_bucket.sh      It makes the bucket the way Bao did, by hand in 2019.
# 2. Write an import block:
#      import {
#        to = aws_s3_bucket.exports
#        id = "homestay-legacy-exports"
#      }
# 3. Write the resource aws_s3_bucket.exports with only the bucket name.
# 4. terraform init, terraform plan. It wants to import 1 and change 1: it would delete two tags.
# 5. Add the tags from the plan to your resource, until the plan says:
#      1 to import, 0 to add, 0 to change, 0 to destroy
# 6. terraform apply
````

**Given.** `make_bucket.sh`, `setup.sh`.

**Solution.** An import block and a resource with the bucket name and both tags. Run: `tests/solutions/import_a_bucket.sh`.

**Check.** the old file is still in the bucket (`s3_keys`); the bucket keeps its tags (`aws`); Terraform manages the bucket (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the bucket is not in the state.

**Hints.**

1. Import needs two blocks: one that says which real thing, and one that describes it. Run `bash make_bucket.sh` before anything else, or there is nothing to import. Then read the last line of the plan.
2. Write an `import` block with `to` and `id`, and a `resource "aws_s3_bucket" "exports"` block. The first plan shows two tags with a minus sign. A minus means that your code does not have them. Add a `tags` map to the resource, then plan again until it says `0 to change`.
3. ```
   import {
     to = aws_s3_bucket.exports
     id = "homestay-legacy-exports"
   }

   resource "aws_s3_bucket" "exports" {
     bucket = "homestay-legacy-exports"

     tags = {
       team  = "data"
       owner = "Bao"
     }
   }
   ```

   Then run `terraform apply`.

#### `undo_the_drift` (exercise): Find a change made by hand, and undo it

**Goal.** See a manual change with -refresh-only and put the code's version back.

**Edit** `playground/undo_the_drift/main.tf`:

````hcl
# Exercise: Find a change made by hand, and undo it
#
# You do not edit this file. It says how production must be.
# 1. terraform init, terraform apply
# 2. bash drift.sh
# 3. terraform plan -refresh-only     What changed outside Terraform? Fill in answers.txt.
# 4. terraform plan                   The same facts, now as "I will put it back".
# 5. terraform apply                  Production is as written again.

resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-prod"

  tags = {
    team  = "data"
    owner = "An"
  }
}

resource "aws_s3_bucket_versioning" "lake" {
  bucket = aws_s3_bucket.lake.id

  versioning_configuration {
    status = "Enabled"
  }
}
````

**Given.** `answers.txt`, `drift.sh`, `setup.sh`.

**Solution.** apply, drift.sh, plan -refresh-only, contractor-7 and Suspended, apply. Run: `tests/solutions/undo_the_drift.sh`.

**Check.** answer: owner_now (`answer`); answer: versioning_now (`answer`); the owner tag is An again (`aws`); versioning is on again (`aws`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the answers are empty.

**Also fails.** Not applying again: LocalStack still has the changed values.

**Hints.**

1. Do the steps in order: apply first, then `bash drift.sh`. A change by hand shows up as an old value, an arrow and a new value. In a refresh-only plan, the new value is on the right.
2. Run `terraform plan -refresh-only` and look for the lines that start with `~`: one in the `tags` of the bucket and one in `versioning_configuration`. Write the two new values into `answers.txt`. Then one normal command repairs both. You do not edit `main.tf`.
3. ```bash
   terraform init
   terraform apply
   bash drift.sh
   terraform plan -refresh-only
   ```

   In `answers.txt`:

   ```
   owner_now = contractor-7
   versioning_now = Suspended
   ```

   Then run `terraform apply` again, so that the real bucket matches the code.

#### `keep_the_change` (exercise): Keep a change made by hand

**Goal.** Accept a manual change by writing it into the code.

**Edit** `playground/keep_the_change/main.tf`:

````hcl
# Exercise: Keep a change made by hand
#
# This time the change is right, and the code is behind.
# 1. terraform init, terraform apply
# 2. bash finance.sh
# 3. terraform plan        It wants to remove the new tag. Do not apply that.
# 4. Add the tag to this file, and plan again. It must say "No changes".
# 5. terraform apply -refresh-only     Type yes. The state now knows about the tag too.

resource "aws_s3_bucket" "lake" {
  bucket = "homestay-lake-finance"

  tags = {
    team = "data"
  }
}
````

**Given.** `finance.sh`, `setup.sh`.

**Solution.** Add cost_center = "FIN-42" to the tags, then apply -refresh-only. Run: `tests/solutions/keep_the_change.sh`.

**Check.** finance's tag is still on the bucket (`aws`); the state knows the tag (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** the tag is missing in LocalStack and in the state.

**Also fails.** Applying the old code: finance's tag is gone.

**Hints.**

1. Read the plan backwards: what Terraform wants to remove is what your code does not have yet. Do not apply that plan.
2. Copy the name and the value of the tag from the line with the minus sign into the `tags` map in `main.tf`. Plan again until it says `No changes`, then run `terraform apply -refresh-only`. If you removed the tag by mistake, run `bash finance.sh` again.
3. ```
     tags = {
       team        = "data"
       cost_center = "FIN-42"
     }
   ```

   `terraform plan` now says `No changes`. Finish with `terraform apply -refresh-only` and type `yes`.

**Quiz topics, Stage 8** (`quiz/stage8.yaml`):

- Why local state fails for a team
- What the lock prevents
- When force-unlock is right
- Why the state bucket is made first
- What the import block needs
- "1 to import, 1 to change": what is missing
- plan or plan -refresh-only
- Drift: when to apply and when to edit the code

### Stage 9 — Working in a team

Needs: Terraform; Docker and LocalStack for the final exercise.

#### `team_workflow` (lesson): Review, test, apply

**Goal.** Describe how a change to infrastructure goes from an idea to production.

**Outline.**

1. A branch, a pull request, a plan in the pull request, a review, an apply.
2. In CI: `terraform fmt -check`, `terraform validate`, `terraform test`, `terraform plan -out`.
3. A saved plan is exactly what was reviewed. It asks no question, and it is refused as stale when the state has changed.
4. A plan file can hold secrets. Treat it like a password.
5. Reviewing: start at the destroy and replace lines.
6. `terraform test`: run blocks, `command = plan`, `assert`, `expect_failures`. With command = plan nothing is built.
7. Dev and prod: the same code, separate state. A folder or a backend key for each. Workspaces share one configuration and one backend, which makes it easy to change the wrong one.

**Drawing.** A conveyor belt: pull request, checks, the plan as a comment, a person with a stamp, apply. The plan file rides the belt from the plan step to apply.

**Worked example.** A test file with one run block for the `greeting` module: pass, then break the code and see it fail.

#### `saved_plan` (exercise): Apply exactly the plan that was reviewed

**Goal.** Save a plan, read it, and apply that file.

**Edit** `playground/saved_plan/main.tf`:

````hcl
# Exercise: Apply exactly the plan that was reviewed
#
# You do not edit this file.
# 1. terraform init
# 2. terraform plan -out=release.tfplan
# 3. terraform show release.tfplan          This is what a reviewer reads.
# 4. terraform apply release.tfplan         No question this time. Why?
# 5. terraform apply release.tfplan         Once more. Read why Terraform refuses.
# Keep release.tfplan. The check reads it.

resource "local_file" "release" {
  filename = "lake/release.json"
  content  = jsonencode({ release = "2020-02", tables = ["bookings", "listings"] })
}
````

**Given.** Nothing else.

**Solution.** init, plan -out=release.tfplan, apply release.tfplan. Run: `tests/solutions/saved_plan.sh`.

**Check.** release.tfplan creates one file (`saved_plan`); the plan is applied (`state_resource`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no release.tfplan, also after a plain apply.

**Also fails.** Saving the plan and not applying it.

**Hints.**

1. `terraform plan` can write its result to a file. `terraform apply` can take that file instead of making a new plan.
2. The option is `-out=release.tfplan`. If you ran a plain `terraform apply` before that, press `x`: the plan would have nothing left to do.
3. ```bash
   terraform init
   terraform plan -out=release.tfplan
   terraform show release.tfplan
   terraform apply release.tfplan
   ```

#### `write_a_test` (exercise): Write a test

**Goal.** Write a test for a good value and one for a bad value.

**Edit** `playground/write_a_test/tests/naming.tftest.hcl`:

````hcl
# Exercise: Write a test
#
# The configuration is in ../main.tf. Do not change it.
# 1. Below, write two run blocks. Both need  command = plan  and a variables block.
#      run "names_the_dev_bucket"    environment = "dev"
#          an assert block: output.bucket_name must equal "homestay-lake-dev"
#      run "refuses_a_typo"          environment = "prd"
#          expect_failures = [var.environment]
# 2. In the folder above this one:  terraform init, then  terraform test
#    It must say: Success! 2 passed, 0 failed.
# The check also runs your tests on two broken copies of main.tf. They must fail there.
````

**Given.** `main.tf`.

**Solution.** Two run blocks with command = plan; an assert in the first, expect_failures in the second. Run: `tests/solutions/write_a_test.sh`.

**Check.** two tests pass, and catch broken code (`tests_pass`).

**Untouched scaffold fails:** the file has no run block: "0 passed, 0 failed" is not enough.

**Also fails.** An assert that is too weak, such as startswith(..., "homestay"): it passes on the copy with the wrong name.

**Hints.**

1. A `run` block has a name in quotes. Inside are `command`, a `variables` block, and what you expect.
2. The first run compares with `==` in an `assert` block, which needs a `condition` and an `error_message`. The second run has no assert: `expect_failures` is a list with the variable's address, without quotes.
3. ```hcl
   run "names_the_dev_bucket" {
     command = plan

     variables {
       environment = "dev"
     }

     assert {
       condition     = output.bucket_name == "homestay-lake-dev"
       error_message = "The dev bucket has the wrong name."
     }
   }
   ```

   The second run has `environment = "prd"` and `expect_failures = [var.environment]`.

#### `final_lake` (exercise): Final exercise: a small data lake

**Goal.** Build a small data lake from requirements, without steps.

**Edit** `playground/final_lake/main.tf`:

````hcl
# Final exercise: A small data lake, from an empty file
#
# Linh wants the production lake. No steps this time: only what must be true at the end.
# <env> is the value of the variable "environment".
#
# Input
#   - A variable "environment" that accepts only dev and prod. It has no default.
#   - terraform.tfvars sets it to prod.
# Storage
#   - aws_s3_bucket.lake, named "homestay-final-<env>", with the tag environment = <env>
#   - The bucket has versioning on.
#   - aws_s3_bucket_public_access_block.lake turns all four public access switches on.
#   - aws_s3_object.bookings puts every CSV file in data/ under bronze/bookings/.
#     Terraform notices when a file changes.
# Access
#   - A policy "homestay-final-<env>-read": list the bucket and read bronze/. Nothing else.
#   - A role "homestay-final-<env>" that glue.amazonaws.com may take, with that policy attached.
# Outputs
#   - bucket_name and role_arn
#
# Split it over more .tf files if you like. When it is applied, run terraform fmt, then press v.
````

**Given.** `data/bookings_2020-01.csv`, `data/bookings_2020-02.csv`, `data/bookings_2020-03.csv`, `setup.sh`.

**Solution.** About 110 lines: the variable, local.name, bucket, versioning, public access block, objects, two policy documents, policy, role, attachment, two outputs. Run: `tests/solutions/final_lake.sh`.

**Check.** environment has no default (`no_default`); refuses another environment (`plan_with`); names follow the variable (`plan_with`); versioning is on (`aws`); public access is blocked (`aws`); your code sets the four switches (`state_resource`), because LocalStack also turns them on by itself; the three files are in bronze (`s3_keys`); Terraform notices when a file changes (`config_refers`); the policy reads bronze, nothing else (`policy_allows`); only Glue may take the role (`aws`); the policy is attached (`aws`); output bucket_name (`output`); output role_arn (`output`); formatted with terraform fmt (`fmt`); nothing left to change (`clean_plan`).

**Untouched scaffold fails:** there is no variable and no resource.

**Also fails.** No public access block in the code, no `etag` or `source_hash`, a default for the variable, a policy that also deletes, and `s3:ListBucket` on `*`.

**Hints.**

1. You have written every part before. Look at your own files in `playground/`: `secure_the_bucket`, `upload_the_data`, `read_only_policy`, `role_for_the_pipeline` and `validate_a_variable`.
2. Start with the variable and a local value `name = "homestay-final-${var.environment}"`. Then work from top to bottom and run `terraform plan` after each part. Use `aws_s3_bucket.lake.arn` in the policy instead of a typed-in arn.
3. The parts that people miss:

   - `terraform.tfvars` holds `environment = "prod"`
   - the policy has two statements: `s3:ListBucket` on the bucket arn, `s3:GetObject` on `"${aws_s3_bucket.lake.arn}/bronze/*"`
   - `for_each = fileset("data", "*.csv")` with an `etag`
   - the role is named `local.name` and the policy `"${local.name}-read"`
   - run `terraform fmt` at the end

   A full solution is in `tests/solutions/final_lake.sh`.

#### `whats_next` (lesson): What to learn next

**Goal.** Know what the course left out and where to go.

**Outline.**

1. What you can do now, in five lines.
2. Before you use a real cloud account: a budget alert, a separate account, `terraform destroy` at the end of the day, no keys in code.
3. Not covered: provisioners, dynamic blocks, workspaces, writing providers, HCP Terraform, ephemeral values and write-only arguments (these keep secrets out of the state).
4. Terraform for data tools: Snowflake and Databricks have providers too, and BigQuery uses `hashicorp/google`. The same plan, apply and state.
5. Clean up: `terraform-learn reset` removes the course's containers and stops LocalStack. It also deletes progress and the work in `playground/`. `.providers/` holds 850 MB you may delete.
6. Next: the CI/CD course teaches pipelines (it does not use Terraform); the capstone puts all courses together.

**Drawing.** A map: terminal, git, SQL, Python, Docker, the tool courses with Terraform marked "you are here", capstone.

**Worked example.** None. This page is short.

**Quiz topics, Stage 9** (`quiz/stage9.yaml`):

- What a saved plan guarantees
- When a saved plan is stale
- What to read first in a review
- assert or expect_failures
- What command = plan means in a test
- Dev and prod: same code, separate state
- What to do before using a real account
