# Roles, policies and least privilege

Your lake has buckets and files. Now you say who may do what with them. On AWS that is the job of **IAM** (Identity and Access Management).

## Who, what, on what, yes or no

Every permission answers four questions.

| Question | IAM word | Example |
|---|---|---|
| Who? | **principal** | a Glue job, a person |
| What? | **action** | `s3:GetObject` (read a file) |
| On what? | **resource** | the files under `gold/` |
| Yes or no? | **effect** | `Allow` or `Deny` |

A **policy** is a JSON document with a list of statements. Each statement holds an effect, actions and resources. A permission policy does not name the principal: it applies to whatever it is attached to. The trust policy, below, does name one.

## The bucket and the files in it

IAM names every thing with an **ARN** (Amazon Resource Name). S3 has two kinds:

| ARN | What it names | An action that needs it |
|---|---|---|
| `arn:aws:s3:::homestay-lake` | the bucket | `s3:ListBucket`, see the file names |
| `arn:aws:s3:::homestay-lake/gold/*` | the objects under `gold/` | `s3:GetObject`, read a file |

`*` stands for any text. Put an action on the wrong kind of ARN and it allows nothing.

![One bucket, homestay-lake, with three files. The bucket ARN arn:aws:s3:::homestay-lake goes with s3:ListBucket, which shows the names of all files. The object ARN arn:aws:s3:::homestay-lake/gold/* goes with s3:GetObject and points at gold/daily.csv only.](../../images/stage7/iam_policies/02_two_arns.png)

`s3:ListBucket` on the bucket shows the names of **all** its files, also those under `bronze/`. Only their content stays closed.

## Let Terraform write the JSON

A **data source** is a block that reads or computes something and creates nothing. `data "aws_iam_policy_document"` takes `statement` blocks and gives you the JSON in its `json` attribute. `effect` is `Allow` when you leave it out.

`aws_iam_policy` then stores that JSON in AWS under a name. You can also write the JSON yourself with `jsonencode`, as one exercise file does. The policy is the same.

## Policy, role, trust policy

A **role** is a hat with policies on it. Who wears the hat gets those rights, for a while.

The **trust policy** is the doorman: it says who may put the hat on. It is also a policy document, with the action `sts:AssumeRole` and a `principals` block. An AWS service is named like `glue.amazonaws.com`.

![A Glue job wants to take a role. The doorman, the trust policy, lists who may take it: glue.amazonaws.com. The role is drawn as a hat. A card hangs from it, the policy: s3:ListBucket on the bucket and s3:GetObject on gold/*. In the bucket, gold/ can be read, silver/ and bronze/ are closed.](../../images/stage7/iam_policies/01_role_hat.png)

So a working role has four pieces:

| Piece | Block | Says |
|---|---|---|
| Trust policy | `data "aws_iam_policy_document"`, used in `assume_role_policy` | who may take the role |
| Role | `aws_iam_role` | the hat itself |
| Permission policy | `aws_iam_policy` | what the wearer may do |
| Attachment | `aws_iam_role_policy_attachment` | this policy hangs on this role |

Without the attachment, the role exists and the policy exists, but the role can do nothing with it.

## Least privilege

**Least privilege** means: start with nothing, then add only what the job needs.

`s3:*` on `*` means every S3 action on every bucket of the account. That includes reading the payroll files and deleting the whole lake. People write it to make an error go away. Do not.

## Allow and Deny

- What no statement allows is refused. You do not need to write a `Deny` for it.
- An explicit `Deny` always wins over an `Allow`.

Each action in a statement applies to each resource in that statement. Two actions and two resources in one statement make four permissions. When actions belong to different places, write separate statements.

## Worked example

A dashboard may read the reports of the company, but not the salary reports.

```hcl
data "aws_iam_policy_document" "dashboard" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::homestay-demo-reports/reports/*"]
  }

  statement {
    effect    = "Deny"
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::homestay-demo-reports/reports/salaries/*"]
  }
}

resource "aws_iam_policy" "dashboard" {
  name   = "homestay-demo-dashboard"
  policy = data.aws_iam_policy_document.dashboard.json
}
```

The dashboard runs on AWS Lambda, so Lambda may take the role:

```hcl
data "aws_iam_policy_document" "who" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "dashboard" {
  name               = "homestay-demo-dashboard"
  assume_role_policy = data.aws_iam_policy_document.who.json
}

resource "aws_iam_role_policy_attachment" "dashboard" {
  role       = aws_iam_role.dashboard.name
  policy_arn = aws_iam_policy.dashboard.arn
}
```

After `terraform apply`, ask `terraform console` for the JSON:

```console
$ echo 'data.aws_iam_policy_document.dashboard.json' | terraform console
<<EOT
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::homestay-demo-reports/reports/*"
    },
    {
      "Effect": "Deny",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::homestay-demo-reports/reports/salaries/*"
    }
  ]
}
EOT
```

Each `statement` block became one entry. A list with one item is written as plain text. `Version` is the version of the policy language. It is not a date of yours.

Before the first apply, `terraform console` answers `(known after apply)`. `terraform plan` already shows the content, as `jsonencode({...})`.

Then check what hangs on the role:

```console
$ docker exec tf-localstack awslocal iam list-attached-role-policies --role-name homestay-demo-dashboard
{
    "AttachedPolicies": [
        {
            "PolicyName": "homestay-demo-dashboard",
            "PolicyArn": "arn:aws:iam::000000000000:policy/homestay-demo-dashboard"
        }
    ]
}
```

## LocalStack stores policies but does not enforce them

The free LocalStack keeps your policies and checks nothing. To show it, the example folder also made the bucket `homestay-demo-reports` with one file, `reports/monthly.txt`. Then a user with **no policy at all** got its own key. These commands ran inside the LocalStack container with that key:

```console
$ awslocal s3 cp s3://homestay-demo-reports/reports/monthly.txt -
42 bookings
$ awslocal s3 rm s3://homestay-demo-reports/reports/monthly.txt
delete: s3://homestay-demo-reports/reports/monthly.txt
```

On real AWS both commands end with an access error. So "it works on LocalStack" says nothing about your policy. The course reads the text of your policy instead. On real AWS, IAM is enforced, costs nothing, and roles and policies stay until you delete them.

## Do the exercises

LocalStack must run, as in Stage 6. Each exercise has its task at the top of `main.tf`. You are done when `terraform apply` succeeds and `v` passes.

To read your policy, run `terraform plan` before the apply, or `terraform state show aws_iam_policy.<label>` after it. Read it line by line: which action, on which ARN?

## Common mistakes

- `s3:GetObject` on the bucket ARN. No file can be read.
- `s3:ListBucket` on `.../*`. Nothing can be listed.
- `/*` right after the bucket name. Every layer is readable, not only one.
- Two actions and two resources in one statement. It allows more than you meant.
- A role and a policy, but no attachment.
- Trusting LocalStack to refuse what your policy does not allow.

Press `n` to move on.
