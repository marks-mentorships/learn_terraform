# Learn Terraform

An interactive course that teaches infrastructure as code in your terminal. You describe files, containers and cloud storage in text, and Terraform builds them. You start with one file on your own disk and end with a small data lake: a bucket, its settings, its data and the rights to read it.

There is no cloud account and no bill. The first stages use plain files. Then you use Docker on your own computer, and [LocalStack](https://docs.localstack.cloud/), a program that answers like AWS.

## Who it is for

Students and people early in their career who want to become a data analyst, analytics engineer or data engineer. You should be able to use the terminal and Git, and start a Docker container. You need no Terraform and no AWS knowledge.

## What you'll be able to do

- Write a configuration, read its plan, apply it and clean up
- Spot the line in a plan that would delete data
- Explain what the state file is for, and why it must never be in Git
- Use variables, checks, outputs and `for_each` instead of copy and paste
- Run a Postgres whose data outlives its container
- Write a module and move existing resources into it
- Build an S3 data lake with an IAM policy that allows only what a job needs
- Share state with a team, import what already exists, and handle changes made by hand
- Save a plan for review, and test a configuration

## What you need

| What | For |
| --- | --- |
| **Mac**, or **Windows with WSL** (Ubuntu) | everything |
| **git** and **uv** | the course itself. [learn_terminal](https://github.com/marks-mentorships/learn_terminal) sets them up |
| **Terraform** 1.11 or newer | every stage |
| **Docker**, running | Stage 4, and Stages 6 to 9 |
| Free ports 8088, 5544 and 4566 | Stages 4 and 6 to 9 |
| An internet connection | each `terraform init` |
| About 3.5 GB of free disk | providers and images |

### Install Terraform on a Mac

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
terraform version
```

### Install Terraform on Windows (WSL)

Run this in Ubuntu, not in PowerShell:

```bash
sudo apt update && sudo apt install -y wget gpg lsb-release
wget -qO- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y terraform
terraform version
```

## Start

```bash
cd ~
git clone https://github.com/marks-mentorships/learn_terraform.git
cd learn_terraform
uv venv --python 3.13
source .venv/bin/activate
uv pip install -e .
terraform-learn
```

`terraform-learn doctor` checks your computer. It also asks for Docker, which you do not need before Stage 4. While the course's own LocalStack or containers run, it reports their ports as FAIL. That is expected.

Next time, only this:

```bash
cd ~/learn_terraform
source .venv/bin/activate
terraform-learn
```

The course remembers where you stopped.

## How it works

The course runs in one terminal tab. Do the exercises in a second tab (Mac: **Cmd + T**, Windows Terminal: **Ctrl + Shift + D**).

Every course key needs **Enter**: "press `v`" means type `v`, then press Enter.

1. Press `l` to read the lesson in your browser.
2. Open the exercise file in your editor. The task is at the top of the file.
3. In the second tab, prepare the tab once, go to the exercise folder and run Terraform:

```bash
source ~/learn_terraform/env.sh
cd ~/learn_terraform/playground/first_file
terraform init
terraform apply
```

4. Press `v` in the course tab to check your work. Press `n` when it passes.

`env.sh` makes all exercises share one copy of the providers, and tells Terraform where Docker is.

| Key | Action |
| --- | --- |
| `l` | Open the lesson in your browser |
| `v` | Check your work |
| `h` | Show all the hints. The last one gives the solution, so try first |
| `n` | Next item. An exercise must pass first. `terraform-learn list` shows an exercise as done once it passes, and a lesson once you press `n` |
| `p` | Previous item |
| `s` | Skip an exercise you already know |
| `c` | Open the full curriculum |
| `x` | Start this exercise again: a fresh folder, and its containers and buckets are removed |
| `r` | Start over from the first item |
| `q` | Quit |

A quiz follows each stage. Type the letter of your answer, then press Enter. To get a stage's quiz again, run `terraform-learn quiz --stage 2`, with the number from the stage's title (the first stage is 0).

From Stage 6 on you need LocalStack. Start it like this:

```bash
docker compose -f ~/learn_terraform/setup/compose.yaml up -d
```

LocalStack forgets everything when it stops. If a plan suddenly wants to create all your buckets again, check that LocalStack is running, then run `terraform apply`.

## Study with an AI tutor

If you use an AI coding agent (Claude Code, Codex, Copilot, Cursor or Gemini CLI), the course has a tutor for it. Open the agent in the course folder and type:

```
tutor me
```

- The tutor asks a few questions to see what you already know. Then it teaches with one question at a time.
- Say `I'm stuck` when an exercise does not pass. The tutor checks your file with the course's own check and helps you find the mistake. It does not hand you the solution.
- Say `resume` next time. The tutor keeps your skill map in `tutor-state.md`, a private file that git ignores.
- Say `just tell me` if you want the answer to one question anyway.

You do not need an agent for the course. Everything works without one.

## Stages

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

## What it changes on your computer

- Everything you build with files stays in `playground/`. The providers are in `.providers/`.
- Containers have names that start with `tf-`. `terraform-learn reset` removes them, together with your exercise folders.
- The course never talks to a real AWS account. Its AWS exercises use fixed fake keys and addresses on your own computer, even if you have an AWS account set up.

## Where this course fits

1. [learn_terminal](https://github.com/marks-mentorships/learn_terminal): the terminal
2. [learn_git_github](https://github.com/marks-mentorships/learn_git_github): Git and GitHub
3. Learn SQL
4. Learn Python
5. Learn Docker
6. The tool courses: **Learn Terraform** (this course), and others such as [learn_snowflake](https://github.com/marks-mentorships/learn_snowflake) and [learn_ai_agents](https://github.com/marks-mentorships/learn_ai_agents)
7. The capstone project

You need the terminal, Git and Docker courses before this one. SQL and Python help, but no exercise asks you to write either.

## For contributors

`CLAUDE.md` is the authoring guide. `SPEC.md` is the design of every lesson and exercise, the pinned versions, the data and the verifier.
