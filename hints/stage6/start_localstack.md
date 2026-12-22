## Hint 1

In the PORTS column of `docker compose ps`, look for the part with the arrow, `->`.

## Hint 2

The number before the arrow is the port on your computer. It goes into all three endpoints. If the container is missing, read `docker logs tf-localstack`.

## Hint 3

All three endpoints are `"http://localhost:4566"`. Then add:

```hcl
output "account_id" {
  value = data.aws_caller_identity.me.account_id
}
```
