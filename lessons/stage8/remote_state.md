# State for a team

Until now, the state of each folder sat in a file next to your code. That is fine while you are the only person. The homestay company now has two people on the same setup: Linh and An.

## Two laptops, two state files

The state is Terraform's record of what it has made. By default it is the file `terraform.tfstate` in the folder. Git does not carry it to your colleague, and it should not: the state can hold secrets.

Linh applies this code on her laptop:

```
resource "random_pet" "bookings" {
  prefix = "homestay-bookings"
}
```

An has the same code, but not Linh's state file. Before the team shared the state, An's plan said this:

```
  # random_pet.bookings will be created
  + resource "random_pet" "bookings" {
      + id        = (known after apply)
      + length    = 2
      + prefix    = "homestay-bookings"
      + separator = "-"
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

The thing exists already, but An's Terraform knows nothing about it. With real resources, the second apply makes a duplicate or fails because the name is taken.

## A backend is where the state lives

A **backend** is the place where Terraform keeps the state. The default backend is `local`: a file in the folder. A team uses a shared one. Here it is a bucket, through the `s3` backend:

```
terraform {
  backend "s3" {
    bucket       = "homestay-lesson8-state"
    key          = "bookings/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
```

- `bucket` is the bucket that holds the state.
- `key` is the path of the state file inside the bucket. Each configuration needs its own key.
- `region` is the region of the bucket.
- `use_lockfile = true` turns on the lock. More on that below.

![Linh and An work at two laptops. One bucket between them holds terraform.tfstate and terraform.tfstate.tflock. An's apply holds the lock, so Linh's plan has to wait.](../../images/stage8/remote_state/01_one_state_one_lock.png)

## No variables in a backend

Terraform reads the backend block before it reads anything else. So the block cannot use variables:

```
Error: Variables not allowed

  on backend.tf line 7, in terraform:
   7:     bucket = var.b

Variables may not be used here.
```

Settings that are secret, or true only on one computer, go in a separate file. You pass it to `init`:

```bash
terraform init -backend-config=localstack.hcl
```

`localstack.hcl` holds what only LocalStack needs:

```
access_key                  = "test"
secret_key                  = "test"
use_path_style              = true
skip_credentials_validation = true
skip_metadata_api_check     = true
skip_requesting_account_id  = true
endpoints                   = { s3 = "http://localhost:4566" }
```

On real AWS you do not need most of this, and you never write keys into a file in the repository.

## Moving an existing state

Linh already has a local state. After she adds the backend block, Terraform stops until she runs `init`:

```
Error: Backend initialization required, please run "terraform init"

Reason: Initial configuration of the requested backend "s3"
...
```

`init` sees the old state and asks what to do with it:

```
Initializing the backend...
Do you want to copy existing state to the new backend?
  Pre-existing state was found while migrating the previous "local" backend to the
  newly configured "s3" backend. No existing state was found in the newly
  configured "s3" backend. Do you want to copy this state to the new "s3"
  backend? Enter "yes" to copy and "no" to start with an empty state.

  Enter a value: 

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.
...
```

Answer `yes`. With `no`, the new state is empty and Terraform forgets what it made.

Afterwards the state is in the bucket. The local `terraform.tfstate` is an empty file, and `terraform.tfstate.backup` holds the old copy. `terraform state list` still works, because it reads from the bucket.

If you change the backend settings later, `init` stops and offers two flags. `-migrate-state` copies the state to the new place. `-reconfigure` does not copy it.

## The lock

Two applies at the same time could overwrite each other's state. With `use_lockfile = true`, Terraform first writes a second object next to the state: `terraform.tfstate.tflock`. This is the **lock**. Terraform deletes it when the command ends.

`plan` takes the lock too, not only `apply`.

## Worked example: An holds the lock

An runs `terraform apply`. It stops at `Enter a value:` and An goes for lunch. The bucket now holds two objects:

```
2026-12-22 13:47:09        724 bookings/terraform.tfstate
2026-12-22 13:47:43        247 bookings/terraform.tfstate.tflock
```

Linh runs `terraform plan`:

```
Error: Error acquiring the state lock

Error message: operation error S3: PutObject, https response error
StatusCode: 412, RequestID: 2af6328a-2c01-420a-80a9-f098e2241e6f, HostID:
s9lzHYrFp76ZVxRcpX9+5cjAnEH2ROuNkd2BHfIa6UkFVdtjf5mKR3/eTPFvsiP/XV/VLi31234=,
api error PreconditionFailed: At least one of the pre-conditions you
specified did not hold
Lock Info:
  ID:        0a7f4792-fba3-6e93-864d-88f5450e8667
  Path:      homestay-lesson8-state/bookings/terraform.tfstate
  Operation: OperationTypeApply
  Who:       an@an-laptop
  Version:   1.16.1
  Created:   2026-12-22 13:47:43.925074 +0000 UTC
  Info:      

...
```

Read it line by line:

- `StatusCode: 412` and `PreconditionFailed`: Linh's Terraform tried to write the lock object, and one was there already.
- `ID`: the number of this lock. `force-unlock` needs it.
- `Path`: which state is locked.
- `Operation`: what the other person is doing. Here, an apply.
- `Who`: the person and the computer. Ask this person.
- `Created`: when the lock was taken, in UTC.

The right move is to wait, or to ask An.

## force-unlock

A lock can stay behind when a laptop loses power or a CI job is killed. Then nobody is working, but the lock object is still there. You remove it with the ID from the error:

```bash
terraform force-unlock 0a7f4792-fba3-6e93-864d-88f5450e8667
```

```
Do you really want to force-unlock?
  Terraform will remove the lock on the remote state.
  This will allow local Terraform commands to modify this state, even though it
  may still be in use. Only 'yes' will be accepted to confirm.

  Enter a value: 
Terraform state has been successfully unlocked!
...
```

Use it only when you are sure that nobody is working. If An's apply is still running, you take away its protection.

## The state bucket comes first

Terraform cannot keep its state in a bucket that it has not made yet. So somebody makes the state bucket before the first `init`, outside this configuration: by hand, or with a small separate configuration.

Turn on **versioning** for it. The bucket then keeps old copies of the state, and you can get one back after a mistake. Also keep the bucket private: the state can hold secrets.

## Older guides use DynamoDB

Many guides lock with a DynamoDB table and the argument `dynamodb_table`. Terraform now warns about it:

```
...
The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
...
```

`use_lockfile` needs Terraform 1.11 or newer to be a stable feature.

## Reading another team's outputs

One configuration can read the outputs of another through its state. The data source is `terraform_remote_state`. Linh's configuration has an output:

```
output "bookings_name" {
  value = random_pet.bookings.id
}
```

Another folder reads it:

```
data "terraform_remote_state" "bookings" {
  backend = "s3"
  config = {
    bucket                      = "homestay-lesson8-state"
    key                         = "bookings/terraform.tfstate"
    region                      = "us-east-1"
    access_key                  = "test"
    secret_key                  = "test"
    use_path_style              = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    endpoints                   = { s3 = "http://localhost:4566" }
  }
}

output "from_the_other_team" {
  value = data.terraform_remote_state.bookings.outputs.bookings_name
}
```

```
...
Outputs:

from_the_other_team = "homestay-bookings-giving-locust"
```

Whoever reads outputs this way can read the whole state, secrets included. You do not practise this one.

## Common mistakes

- **Answering `no` to "copy existing state".** The new state is empty, and the next plan wants to create everything again.
- **Leaving out `use_lockfile = true`.** It works without any error, and two people can write at the same time.
- **Two configurations with the same `key`.** They share one state and each wants to destroy the other's resources.
- **`force-unlock` while a colleague is working.** Check `Who`, then ask.
- **Variables in the backend block.** Use `-backend-config=FILE`.

Press `n` to move on.
