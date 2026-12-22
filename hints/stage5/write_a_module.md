## Hint 1

Read the `module "docs"` block and the `output "files"` block in the outer `main.tf`. They tell you the names of the variables and of the output.

## Hint 2

Build the text in two steps: a title line, and one line for each column. `[for c in var.columns : "- ${c}\n"]` gives a list, and `join("", list)` makes one text.

## Hint 3

`join` accepts more than one list and glues them all, so the title can be a list with one element.

```
resource "local_file" "doc" {
  filename = "docs/${var.table}.md"
  content  = join("", ["# ${var.table}\n"], [for c in var.columns : "- ${c}\n"])
}

output "file" {
  value = local_file.doc.filename
}
```

Add `variable "table"` with type `string` and `variable "columns"` with type `list(string)`. All of this goes in `modules/table_doc/main.tf`.
