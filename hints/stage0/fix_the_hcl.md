## Hint 1

Start with the message of `terraform init`. It names a line and asks "Did you mean ...?". Fix that, then run `terraform validate` and read again.

## Hint 2

Two names are almost right: the block type at the bottom and the resource type at the top. One argument name has an extra underscore. One text has no quotes.

## Hint 3

- `local {` is `locals {`
- `"local_files"` is `"local_file"`
- `file_name` is `filename`
- `owner = data-team` is `owner = "data-team"`

Then run `terraform validate` and `terraform fmt`.
