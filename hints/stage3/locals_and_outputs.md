## Hint 1

The block is called `locals`, with an s. You read a value from it with `local.`, without an s.

## Hint 2

The prefix is used three times: in two file names and in one content. Each result you hand out needs an `output` block. The output `report_file` takes its value from the resource, not from a typed text.

## Hint 3

```hcl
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
