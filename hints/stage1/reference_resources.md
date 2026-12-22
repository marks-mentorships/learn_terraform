## Hint 1

A reference is an address and an attribute, with dots between them and without quotes.

## Hint 2

The address is `local_file.bookings`. The two attributes are in the task text. Remove the quotes together with the old values.

## Hint 3

```hcl
    file   = local_file.bookings.filename
    sha256 = local_file.bookings.content_sha256
```
