python3 - <<'E'
p = "main.tf"
s = open(p).read()
s = s.replace("  # TODO: one statement block\n", '''  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
''')
s += '''
resource "aws_iam_role" "pipeline" {
  name               = "homestay-pipeline"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

resource "aws_iam_role_policy_attachment" "pipeline" {
  role       = aws_iam_role.pipeline.name
  policy_arn = aws_iam_policy.write_silver.arn
}
'''
open(p, "w").write(s)
E
terraform init
terraform apply -auto-approve
