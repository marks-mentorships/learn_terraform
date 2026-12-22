# Glossary

Words used in this course. The words every course shares (stage, item, lesson, exercise) are in the [engine glossary](https://github.com/marks-mentorships/learn_engine/blob/main/GLOSSARY.md).

## Terraform

**Infrastructure as code**:
Text files say what must exist, and a program builds it. The files can be reviewed, repeated and kept in Git.

**Declarative**:
You write the end result, not the steps. Terraform works out the steps.

**HCL**:
The language of `.tf` files. It is made of blocks with arguments inside.

**Configuration**:
All `.tf` files in one folder, read together. The order of the files and blocks does not matter.

**Provider**:
A plugin that teaches Terraform one kind of system, such as local files, Docker or AWS. `terraform init` downloads it.

**Lock file**:
`.terraform.lock.hcl`. It records the exact provider versions and their checksums. It belongs in Git.

**Provider cache**:
One shared folder with downloaded providers, here `.providers/`. Each exercise links to it, so nothing is unpacked twice.

**Resource**:
One thing that Terraform creates and manages, such as a file, a container or a bucket.

**Data source**:
A block that reads or computes something and creates nothing, such as `aws_iam_policy_document`.

**Address**:
The name of a resource inside Terraform: its type and label, such as `local_file.readme`. With `for_each` a key follows, such as `local_file.layer["gold"]`.

**Reference**:
An address and an attribute in an expression, such as `local_file.bookings.filename`. It also tells Terraform what must be created first.

**Plan**:
The list of changes Terraform would make to get from the state to the configuration. Making a plan changes no resource.

**Saved plan**:
A plan written to a file with `-out`. `terraform apply` on that file does exactly what was reviewed.

**Apply**:
Carry out a plan and record the result in the state.

**Destroy**:
Remove the resources that the state lists.

**Replacement**:
Destroy a resource and create it again, because an argument cannot be changed in place. The plan marks it with `-/+` and "forces replacement".

**State**:
The file in which Terraform remembers which real things belong to which address. It can hold secrets in plain text, so it does not belong in Git.

**Backend**:
Where the state is kept. The default is a file in the folder. A team uses a shared place, such as an S3 bucket.

**State lock**:
A mark that stops two people from changing the same state at the same time.

**Drift**:
A difference between the real thing and the state, because something changed outside Terraform.

**Refresh-only plan**:
A plan that shows only what changed outside Terraform. Applying it updates the state and leaves the real things alone.

**Import**:
Bring a resource that already exists under Terraform's management, without creating it again.

**Moved block**:
Says that a resource has a new address, so that Terraform does not replace it.

**Removed block**:
Tells Terraform to stop managing a resource. With `destroy = false` the real thing stays.

**Variable**:
An input of a configuration. Its value comes, for example, from a default, a `.tfvars` file or `-var`.

**Validation**:
A rule inside a variable that refuses a bad value before anything is built.

**Local value**:
A name for an expression inside one module, written in a `locals` block.

**Output**:
A value that a configuration shows after an apply, or that a module gives to its caller.

**Sensitive**:
A mark that hides a value on the screen. It does not hide the value in the state.

**for_each**:
Makes one copy of a resource or module for each element of a map or a set of strings.

**Lifecycle rule**:
A setting inside a resource that changes how Terraform treats it, such as `prevent_destroy` or `ignore_changes`.

**Module**:
A folder of `.tf` files that is used as one building block. The folder where you run Terraform is the root module.

**Terraform test**:
A `.tftest.hcl` file with `run` blocks that check what a configuration does.

## Data lake and AWS

**Data lake**:
Storage that keeps data as files. This course uses three layers: bronze (raw), silver (cleaned) and gold (ready for reports).

**S3**:
The storage service of AWS. It keeps objects in buckets.

**Bucket**:
A named container for objects in S3. On real AWS, two accounts cannot normally use the same bucket name.

**Object**:
One file in a bucket. Its name is its **key**, such as `bronze/bookings/bookings_2020-01.csv`.

**Versioning**:
A bucket setting that keeps the old versions of an object when it is overwritten or deleted.

**Public access block**:
Four bucket settings that stop its content from becoming public.

**ARN**:
Amazon Resource Name, the full name of a thing in AWS, such as `arn:aws:s3:::homestay-lake`. Policies use it.

**IAM**:
The AWS service that decides who may do what.

**Policy**:
A JSON document that allows or denies actions on resources.

**Role**:
An identity with policies that a person or a program takes on for a while. Its **trust policy** says who may take it.

**Least privilege**:
Give only the rights a job needs, and no more.

**LocalStack**:
A program in a container that answers like AWS on your own computer. Version 4.14.0 stores IAM policies but does not enforce them.
