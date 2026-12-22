docker rm -f -v tf-warehouse >/dev/null 2>&1 || true
docker volume rm tf-warehouse-data >/dev/null 2>&1 || true
