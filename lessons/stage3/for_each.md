# for_each: one block, many resources

Tuan copied a resource block three times and changed the city in each copy. In one copy he forgot the file name. Copy and paste is where typos start. `for_each` lets you write the block once.

## One block and a collection

`for_each` takes a **set** of strings or a **map**. A set is a collection without order and without duplicates. A map holds keys with values. Terraform makes one copy of the resource for each element.

Inside the block, `each.key` is the name of the copy and `each.value` is its value. In a set they are the same.

## Addresses

![On the left, one block with for_each makes local_file.layer bronze, silver and gold, each with its own file. On the right, count numbers three cities 0, 1 and 2. After removing Hue, number 1 is replaced and number 2 is destroyed.](../../images/stage3/for_each/01_names_or_numbers.png)

Each copy has its own address, with the key in brackets: `local_file.layer["bronze"]`. In the shell, put the whole address in single quotes:

```bash
terraform state show 'local_file.city["Hue"]'
```

Without them, zsh says `no matches found`, and bash removes the double quotes, so Terraform cannot read the address.

## count, and why names are better

`count = 3` also makes copies, but it numbers them: `[0]`, `[1]`, `[2]`. Here `count` reads three cities from a list:

```hcl
variable "cities" {
  type    = list(string)
  default = ["Hanoi", "Hue", "Da Nang"]
}

resource "local_file" "city" {
  count = length(var.cities)

  filename = "out/${var.cities[count.index]}.txt"
  content  = "City: ${var.cities[count.index]}\n"
}
```

`length` counts the elements. `count.index` is the number of the copy. After an apply, `Hue`, the middle city, was removed from the list:

```text
  # local_file.city[1] must be replaced
...
          - City: Hue
          + City: Da Nang
...
  # local_file.city[2] will be destroyed
  # (because index [2] is out of range for count)
...
Plan: 1 to add, 0 to change, 2 to destroy.
```

Da Nang moved from number 2 to number 1, so Terraform touched it too. The same removal with `for_each` touches only Hue:

```text
  # local_file.city["Hue"] will be destroyed
  # (because key ["Hue"] is not in for_each map)
...
Plan: 0 to add, 0 to change, 1 to destroy.
```

Use `for_each` for things with names.

## A list is not a set

A list typed in the code needs `toset`: `for_each = toset(["Hanoi", "Hue"])`. Without it:

```text
Error: Invalid for_each argument

  on main.tf line 2, in resource "local_file" "city":
   2:   for_each = ["Hanoi", "Hue"]

The given "for_each" argument value is unsuitable: the "for_each" argument
must be a map, or set of strings, and you have provided a value of type
tuple.
```

A **tuple** is what Terraform calls a list typed like this. A variable with `type = set(string)` is already a set.

## Worked example: cities

From a set:

```hcl
variable "cities" {
  type    = set(string)
  default = ["Hanoi", "Hue", "Da Nang"]
}

resource "local_file" "city" {
  for_each = var.cities

  filename = "out/${each.key}.txt"
  content  = "City: ${each.value}\n"
}
```

```text
$ terraform apply
...
Plan: 3 to add, 0 to change, 0 to destroy.
...
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.
$ terraform state list
local_file.city["Da Nang"]
local_file.city["Hanoi"]
local_file.city["Hue"]
```

The same from a map, with a region as the value:

```hcl
variable "cities" {
  type = map(string)
  default = {
    "Hanoi"   = "north"
    "Hue"     = "central"
    "Da Nang" = "central"
  }
}

resource "local_file" "city" {
  for_each = var.cities

  filename = "out/${each.key}.txt"
  content  = "${each.key} is in the ${each.value} region\n"
}
```

```text
$ terraform apply
...
Plan: 3 to add, 0 to change, 3 to destroy.
...
Apply complete! Resources: 3 added, 0 changed, 3 destroyed.
$ cat out/Hue.txt
Hue is in the central region
```

The addresses stay the same. The files are replaced because their text changed.

## Data in a file

Other people can edit a list without touching your code. Put it in a YAML file, here `cities.yaml`:

```yaml
- name: Hanoi
  region: north
  open: true
- name: Hue
  region: central
  open: false
- name: Da Nang
  region: central
  open: true
```

`file("cities.yaml")` reads the text of the file. `yamldecode` turns that text into a list of objects.

## A for expression

`for_each` does not take a list of objects. A **for expression** turns the list into a map, and `if` filters it:

```hcl
locals {
  all_cities  = yamldecode(file("cities.yaml"))
  open_cities = { for c in local.all_cities : c.name => c if c.open }
}

resource "local_file" "city" {
  for_each = local.open_cities

  filename = "out/${each.value.region}/${each.key}.txt"
  content  = "City: ${each.value.name}\n"
}
```

Read it as: for every `c` in the list, make an entry with key `c.name` and value `c`, only if `c.open` is true. Here `each.value` is one whole object, so you read its fields with `each.value.region`.

`terraform console` shows what an expression returns. Run `terraform init` first. Type the expression, and type `exit` to leave.

```text
$ terraform console
> local.open_cities
{
  "Da Nang" = {
    "name" = "Da Nang"
    "open" = true
    "region" = "central"
  }
  "Hanoi" = {
    "name" = "Hanoi"
    "open" = true
    "region" = "north"
  }
}
```

Hue is not there. The plan has two files:

```text
      + filename             = "out/central/Da Nang.txt"
...
      + filename             = "out/north/Hanoi.txt"
...
Plan: 2 to add, 0 to change, 0 to destroy.
```

## Common mistakes

- Giving `for_each` a list. Use `toset` or a for expression.
- Using `each.value` without a field when the value is an object.
- An address without single quotes in the shell.
- Changing `count` to `for_each` on applied resources. The addresses change from `[0]` to `["Hanoi"]`, so Terraform destroys the old ones and creates new ones. A `moved` block for each copy prevents that.

Press `n` to move on.
