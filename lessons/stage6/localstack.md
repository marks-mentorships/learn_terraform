# A pretend AWS on your computer

Until now your resources were files and containers. Real data teams also keep data in a cloud. The most used one is AWS. In this stage you build a **data lake**: a store for data files. You do not need an AWS account.

## A bucket holds objects

**S3** is the AWS service that stores files.

- A **bucket** is a named place for files.
- An **object** is one file in a bucket.
- A **key** is the name of an object, such as `bronze/bookings/bookings_2020-01.csv`.

S3 has no real folders. `bronze/bookings/` is only the start of the key. Tools show it as a folder so that you can read the keys.

## LocalStack answers like AWS

**LocalStack** is a program that answers the same requests as AWS. It runs in one container on your computer, on port 4566. It is not AWS. It covers a part of AWS, it forgets its data when it stops, and it does not check permissions.

![main.tf has fake keys and an s3 endpoint on localhost port 4566. plan and apply go to a LocalStack container on your computer, which holds the bucket homestay-demo. The line to real AWS is crossed out: no call goes there.](../../images/stage6/localstack/01_your_computer_not_aws.png)

Start it in your second tab:

```bash
source ~/learn_terraform/env.sh
docker compose -f ~/learn_terraform/setup/compose.yaml up -d
docker compose -f ~/learn_terraform/setup/compose.yaml ps
```

```
NAME            IMAGE                          COMMAND                  SERVICE      CREATED         STATUS                   PORTS
tf-localstack   localstack/localstack:4.14.0   "docker-entrypoint.sh"   localstack   2 minutes ago   Up 2 minutes (healthy)   4510-4559/tcp, 5678/tcp, 127.0.0.1:4566->4566/tcp
```

`127.0.0.1:4566->4566/tcp` means: port 4566 on your computer leads to port 4566 in the container. The other ports are not opened on your computer.

## The provider block

The `aws` provider normally talks to real AWS. These lines point it at LocalStack:

```hcl
provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    s3  = "http://localhost:4566"
    iam = "http://localhost:4566"
    sts = "http://localhost:4566"
  }
}
```

| Line | What it does |
|---|---|
| `region` | The AWS region. Real AWS has data centres in many regions. |
| `access_key`, `secret_key` | The sign-in. LocalStack accepts any value. |
| `s3_use_path_style` | Puts the bucket name in the path, `localhost:4566/my-bucket`, not in the host name. |
| `skip_credentials_validation` | Does not ask AWS first whether the keys are good. |
| `skip_metadata_api_check` | Does not look for a sign-in on a cloud server. |
| `skip_requesting_account_id` | Does not look up the account number when it starts. |
| `endpoints` | The address for each service: S3 (files), IAM (permissions), STS (who am I). |

**Safety.** The keys in the block win over any AWS sign-in on your computer. The three services go to `localhost`. So this code cannot change a real account, even if you have one. A service that is not in `endpoints` would go to real AWS, which refuses the key `test`.

## Look inside

The AWS command line tool is already inside the container, under the name `awslocal`. There is nothing to install.

```bash
docker exec tf-localstack awslocal s3 ls
```

It lists the buckets. It prints nothing when there are none.

## A worked example

This code asks who is signed in, and makes one bucket. A **data source** reads something and creates nothing.

```hcl
data "aws_caller_identity" "me" {}

output "caller_arn" {
  value = data.aws_caller_identity.me.arn
}

resource "aws_s3_bucket" "demo" {
  bucket = "homestay-demo"
}
```

After `terraform init`, `terraform apply` prints:

```
data.aws_caller_identity.me: Reading...
data.aws_caller_identity.me: Read complete after 1s [id=000000000000]
...
Plan: 1 to add, 0 to change, 0 to destroy.
...
aws_s3_bucket.demo: Creating...
aws_s3_bucket.demo: Creation complete after 0s [id=homestay-demo]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

caller_arn = "arn:aws:iam::000000000000:root"
```

The account `000000000000` is LocalStack's. No real account has this number. An **arn** is the full name that AWS gives to a thing. It is an attribute: you can read it after AWS has made the resource.

A bucket can also have **tags**, labels as a map. A team uses them to see who owns what:

```hcl
  tags = {
    team = "data"
  }
```

Now ask LocalStack itself:

```bash
docker exec tf-localstack awslocal s3 ls
```

```
2026-12-22 13:47:04 homestay-demo
```

## It forgets, your state does not

LocalStack does not keep its data. When the container stops or restarts, your buckets are gone. The state file on your computer still lists them.

After a restart, `terraform plan` reads the bucket, does not find it, and wants to create it again:

```
aws_s3_bucket.demo: Refreshing state... [id=homestay-demo]
...
  # aws_s3_bucket.demo will be created
...
Plan: 1 to add, 0 to change, 0 to destroy.
```

`terraform apply` puts it back.

When LocalStack is not running at all, `plan` is slow. Then it shows `connection refused` errors, or it says that it will create a bucket that you already made. Run `docker compose ... ps` before you trust such a plan.

The image is pinned to `4.14.0`. Newer LocalStack images ask for an account and a token. Do not change the version.

## On real AWS

To use a real account you would:

1. Remove `endpoints`, the two fake keys, `s3_use_path_style` and the three `skip_` lines.
2. Sign in to AWS with your own account.
3. Choose bucket names that nobody else in the world has.

Real AWS keeps your data after you close your computer. It can cost money. It also checks permissions, which LocalStack does not.

## Common mistakes

- Running `awslocal` on your own computer. It is inside the container: put `docker exec tf-localstack` in front.
- A wrong port in `endpoints`. The error says `connection refused`.
- Forgetting `source ~/learn_terraform/env.sh` in a new tab.
- `failed to get shared config profile`. Your tab has the variable `AWS_PROFILE` with a profile that does not exist. Run `unset AWS_PROFILE`.
- Restarting Docker, then thinking that Terraform lost your bucket. Run `terraform apply` again.

Press `n` to move on.
