## Hint 1

You need one block. It starts with the word `resource` and two labels in quotes: the type and the name.

## Hint 2

Inside the block are two arguments, `filename` and `content`. In the content, `\n` is the line break at the end. Do not forget it.

## Hint 3

```hcl
resource "local_file" "readme" {
  filename = "lake/README.md"
  content  = "Homestay data lake\n"
}
```

Then `terraform init` and `terraform apply`.
