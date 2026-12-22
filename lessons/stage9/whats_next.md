# What to learn next

You have reached the end of the course. This short page says what you can do, what is missing, and where to go.

## What you can do now

- Read a plan, and spot the line that would delete data.
- Write and change a configuration with variables, `for_each` and modules.
- Explain what the state is, share it, import into it and handle drift.
- Build a data lake bucket with a least-privilege policy.
- Save a plan for review and test a configuration.

## Before you use a real cloud account

LocalStack costs nothing, forgives mistakes and does not enforce IAM. A real account does none of that. Do these first:

- Set a **budget alert**, so you get a message when money is spent. It warns you; it does not stop the spending.
- Use a **separate account** for practice, never your company's.
- Run `terraform destroy` at the end of the day, and read what it lists.
- Put **no keys in code**. Not in `.tf` files, not in `.tfvars` files in Git.

## Not covered here

- **Provisioners**: run scripts after a resource is made. Try other ways first.
- **Dynamic blocks**: repeat a nested block inside a resource.
- **Workspaces**: several states for one configuration.
- **Writing providers**: how to teach Terraform a new system.
- **HCP Terraform**: HashiCorp's hosted service for state, plans and applies.
- **Ephemeral values** and **write-only arguments**: they keep secrets out of the state and the plan file.

![A map. The basics (terminal, git, SQL, Python, Docker) lead to the tool courses (Snowflake, Terraform, ingestion, CI/CD). Terraform is marked "you are here". The tool courses lead to the capstone.](../../images/stage9/whats_next/01_the_map.png)

## Terraform for data tools

Terraform is not only for AWS. Snowflake has a provider (`snowflakedb/snowflake`), and so has Databricks (`databricks/databricks`). BigQuery is part of the Google provider (`hashicorp/google`). The words stay the same: plan, apply, state.

## Clean up

In the course folder:

```bash
terraform-learn reset
```

It asks before it does anything. If you say yes, it **deletes your progress and your work in `playground/`**, removes the course's containers and volumes, and stops LocalStack. Copy anything you want to keep first.

The downloaded providers stay in `.providers/`, about 850 MB. You may delete that folder. An exercise folder that used it then needs `terraform init` again.

## Where to go next

- The **CI/CD course** teaches how a server runs checks on every pull request. It does not use Terraform, but the idea is the same.
- The **capstone** builds one small analytics stack from end to end.

Press `n` to take the last quiz.
