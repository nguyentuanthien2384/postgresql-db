```shell
# Create DB
docker exec -i pg_course_db psql -U admin -d postgres -c "CREATE DATABASE ecommerce_db_restore;"

# Restore
docker exec -i pg_course_db pg_restore \
  -U admin \
  -d ecommerce_db_restore \
  -t comments \
  -j 4 \
  --no-owner \
  --no-privileges \
  --clean --if-exists \
  -v \
  < ./backup/ecommerce_db_20261209_222945.dump
```
