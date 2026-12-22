## Hint 1

You need one block. The only thing that differs between the copies is the name of the layer.

## Hint 2

`for_each = var.layers` goes first inside the resource. In the two texts, `${each.key}` stands for the layer.

## Hint 3

```hcl
variable "layers" {
  type    = set(string)
  default = ["bronze", "silver", "gold"]
}

resource "local_file" "layer" {
  for_each = var.layers

  filename = "lake/${each.key}/README.md"
  content  = "Layer: ${each.key}\n"
}
```
