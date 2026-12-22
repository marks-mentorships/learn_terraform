## Hint 1

First look at the data. Run `terraform init`, then `terraform console`. Type `local.all_tables`, and leave with `exit`.

## Hint 2

A for expression that builds a map has four parts: the list to read, the key, the value and the condition. Here you read `local.all_tables`, the key is the table's name and the value is the whole table. In the resource, `each.value` is one table.

## Hint 3

```hcl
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
