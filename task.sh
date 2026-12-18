#!/bin/bash
set -euo pipefail

: "${DB_USER:?Set DB_USER}" "${DB_PASSWORD:?Set DB_PASSWORD}"
export MYSQL_PWD="$DB_PASSWORD"
connection=(--host=127.0.0.1 --protocol=TCP --user="$DB_USER")

backup_dir=$(mktemp -d)
trap 'rm -rf "$backup_dir"' EXIT

mysqldump "${connection[@]}" --no-tablespaces ShopDB > "$backup_dir/full.sql"
mysql "${connection[@]}" ShopDBReserve < "$backup_dir/full.sql"

# The development user can insert rows but cannot update or delete existing ones.
mysqldump "${connection[@]}" --no-tablespaces --no-create-info --skip-triggers \
    --skip-add-locks --skip-disable-keys --complete-insert --insert-ignore \
    ShopDB > "$backup_dir/data.sql"
mysql "${connection[@]}" ShopDBDevelopment < "$backup_dir/data.sql"
