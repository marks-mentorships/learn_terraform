## Hint 1

You need three pieces: a trust document that says who may take the role, the role, and a line that hangs the ready policy on the role. The lesson's worked example has all three for another service.

## Hint 2

The `principals` block goes inside the `statement` block of the trust document. The role takes `assume_role_policy`. `aws_iam_role_policy_attachment` needs the role's `name` and the policy's `arn`. Use references, not typed text.

## Hint 3

Inside the `trust` document:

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
