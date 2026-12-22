# Settings and files of a data lake

A bucket is made with one short resource. A safe bucket needs more. Then it needs files.

## Settings are resources of their own

The AWS provider does not put every setting inside `aws_s3_bucket`. Most settings are separate resources that name the bucket with `bucket = aws_s3_bucket.demo.id`. The reference also tells Terraform to create the bucket first.

![A bucket with three layers. bronze holds bookings_2020-03.csv, with an older version of the same file behind it, kept by versioning. silver holds a cleaned file and gold a daily file. A lock on the side is the public access block with four switches, all on.](../../images/stage6/lake_settings/01_a_bucket_with_three_layers.png)

## Versioning

Without versioning, a new upload replaces the old file. It is gone. With **versioning**, S3 keeps the older versions, so an overwritten or deleted object can come back.

```hcl
resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id

  versioning_configuration {
    status = "Enabled"
  }
}
```

Old versions take space. On real AWS you pay for each one.

## Public access block

The **public access block** stops anyone on the internet from reading your bucket. It is the resource `aws_s3_bucket_public_access_block`, with four switches:

| Switch | When `true` |
|---|---|
| `block_public_acls` | Refuses new public permissions on a bucket or object. |
| `ignore_public_acls` | Ignores public permissions that already exist. |
| `block_public_policy` | Refuses a new bucket policy that opens the bucket to everyone. |
| `restrict_public_buckets` | Limits a bucket that has a public policy to its own account. |

AWS turns all four on for new buckets since April 2023, and LocalStack does too. Write them down anyway. Then they are visible in the code, and a plan shows it when someone turns one off.

## Layers

A data lake often has three layers, written as the start of each key:

- `bronze/`: the data as it arrived.
- `silver/`: cleaned data.
- `gold/`: data ready for reports.

## Upload a file

`aws_s3_object` is one object. This example has a small file, `config/fees.csv`:

```
district,fee_percent
Hoan Kiem,12
Tay Ho,10
```

```hcl
resource "aws_s3_object" "fees" {
  bucket = aws_s3_bucket.demo.id
  key    = "bronze/config/fees.csv"
  source = "config/fees.csv"
  etag   = filemd5("config/fees.csv")
}
```

- `key` is the name in the bucket. `source` is the file on your computer.
- `filemd5(...)` computes a short fingerprint of the file's content. `etag` stores it.

Now add one line, `Ba Dinh,11`, to the file and run `terraform plan`:

```
  # aws_s3_object.fees will be updated in-place
  ~ resource "aws_s3_object" "fees" {
      ~ etag                                  = "059361f68768b5dd52c8724bf73602b3" -> "c0fc170aff114b9cc92f2868a481148e"
        id                                    = "homestay-demo/bronze/config/fees.csv"
        tags                                  = {}
      ~ version_id                            = "AaKeAjpKedi9dpUwpIioOzSD1icCHai8" -> (known after apply)
        # (28 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

`~` means an update in place. After `terraform apply`, LocalStack holds both versions of the object, because versioning is on:

```bash
docker exec tf-localstack awslocal s3api list-object-versions --bucket homestay-demo --query 'Versions[].[Key,IsLatest,Size]' --output text
```

```
bronze/config/fees.csv	True	55
bronze/config/fees.csv	False	44
```

**Without `etag`, Terraform does not see that the content changed.** The path in `source` is the same, so the plan says `No changes`. The bucket keeps the old file.

On real AWS, `etag` does not work for objects that are encrypted with a KMS key, or for large files that are uploaded in parts. Use `source_hash = filemd5(...)` there. It also notices when your local file changes.

## Many files

`fileset(folder, pattern)` returns the names of the files that match:

```bash
echo 'fileset("config", "*.csv")' | terraform console
```

```
toset([
  "fees.csv",
])
```

The folder also held `readme.txt`. The pattern `*.csv` left it out. The result is a set, so `for_each` can use it. Then `each.value` is one file name. The names have no folder in front, so you write the folder yourself: `"config/${each.value}"`.

## Which files belong in Terraform

Terraform suits small files that rarely change: settings, lookup tables. New data that arrives every day is the job of a pipeline. Terraform creates the bucket, the pipeline fills it.

## Common mistakes

- Leaving out `etag`, then wondering why the bucket has the old file.
- Writing the bucket name as text in the settings resources. Use `aws_s3_bucket.demo.id`.
- A pattern of `*`, which also uploads notes and other files that are not data.
- Changing the `bucket` argument of an existing bucket. The plan says `-/+`: the bucket is destroyed and a new one is made.

Press `n` to move on.
