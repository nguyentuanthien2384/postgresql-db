```shell
docker exec -i pg_course_db pg_dump \
  -U admin \
  -d ecommerce_db \
  -Fc \
  > ./backup/ecommerce_db_$(date +%Y%m%d_%H%M%S).dump
```
