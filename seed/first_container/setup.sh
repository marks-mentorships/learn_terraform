# Remove the container of an earlier try. Terraform forgot it when this folder was rebuilt.
docker rm -f tf-docs >/dev/null 2>&1 || true
