#!/usr/bin/env bash
set -euo pipefail

# Provisions 20 trainee DB users, 20 legacy DBs (PHP 5.6 compatible),
# and 20 migrated DBs (PHP 8.x compatible) inside a MariaDB/MySQL Docker container.
#
# Usage:
#   ./database/provision_20_trainees.sh <container_name_or_id> <root_password> [mariadb|mysql]

CONTAINER="${1:-1088629632fe}"
ROOT_PASS="${2:-}"
DB_CLIENT="${3:-mariadb}"
COUNT=20

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "$ROOT_PASS" ]]; then
  read -r -s -p "Enter $DB_CLIENT root password for container '$CONTAINER': " ROOT_PASS
  echo ""
fi

run_sql() {
  local sql_file="$1"
  local db_name="${2:-}"
  if [[ -n "$db_name" ]]; then
    docker exec -i -e "MYSQL_PWD=$ROOT_PASS" "$CONTAINER" "$DB_CLIENT" -u root "$db_name" < "$sql_file"
  else
    docker exec -i -e "MYSQL_PWD=$ROOT_PASS" "$CONTAINER" "$DB_CLIENT" -u root < "$sql_file"
  fi
}

echo "[1/3] Creating 20 trainee users, 20 legacy DBs, and 20 PHP 8.x DBs..."
run_sql "$SCRIPT_DIR/provision_20_users_and_dbs.sql"

CREDS_FILE="$SCRIPT_DIR/trainees_credentials.csv"
echo "username,password,legacy_db,php8_db" > "$CREDS_FILE"

echo "[2/3] Loading schemas and seed data into all 40 databases..."
for i in $(seq -w 1 "$COUNT"); do
  USER="trainee${i}"
  PASS="Trainee${i}#Med"
  LEGACY_DB="medcare_legacy_${i}"
  PHP8_DB="medcare_php8_${i}"

  echo "  -> Provisioning $USER : $LEGACY_DB (PHP 5.6) & $PHP8_DB (PHP 8.x)"
  run_sql "$SCRIPT_DIR/schema_legacy_tables.sql" "$LEGACY_DB"
  run_sql "$SCRIPT_DIR/seed_tables.sql"          "$LEGACY_DB"
  run_sql "$SCRIPT_DIR/schema_php8_tables.sql"   "$PHP8_DB"
  run_sql "$SCRIPT_DIR/seed_php8_tables.sql"     "$PHP8_DB"

  echo "$USER,$PASS,$LEGACY_DB,$PHP8_DB" >> "$CREDS_FILE"
done

echo "[3/3] Credentials saved to $CREDS_FILE"
echo "Done! Created $COUNT users and $((COUNT * 2)) databases."
