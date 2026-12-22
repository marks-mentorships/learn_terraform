docker rm -f -v tf-prod-warehouse >/dev/null 2>&1 || true
docker volume rm tf-prod-data >/dev/null 2>&1 || true
