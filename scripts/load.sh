#!/usr/bin/env bash
# Rebuild ONLY the selected local project database, then load SQL files 01-06.
set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

usage() {
    cat <<'USAGE'
Usage: ./scripts/load.sh [--dry-run | --help]

Deletes and recreates DB_NAME (default: comp345_final_project), then runs
sql/01_schema.sql through sql/06_indexes.sql in order. Existing data is lost.
Use --dry-run to print the generated SQL without connecting to MySQL.
Connection settings and password/login-path instructions are in README.md.
USAGE
}

(( $# <= 1 )) || { usage >&2; exit 2; }
case "${1:-}" in
    --help|-h) usage; exit 0 ;;
    --dry-run|'') ;;
    *) usage >&2; exit 2 ;;
esac

validate_database_name

sql_files=(
    01_schema.sql
    02_seed.sql
    03_views.sql
    04_functions.sql
    05_triggers.sql
    06_indexes.sql
)

# Check every input before emitting the destructive reset statements.
for file in "${sql_files[@]}"; do
    [[ -r "$PROJECT_ROOT/sql/$file" ]] || fail "Missing or unreadable SQL file: sql/$file"
done

emit_sql() {
    printf 'DROP DATABASE IF EXISTS `%s`;\n' "$DB_NAME"
    printf 'CREATE DATABASE `%s` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;\n' "$DB_NAME"
    printf 'USE `%s`;\n\n' "$DB_NAME"
    for file in "${sql_files[@]}"; do
        printf "SELECT 'Loading %s' AS step;\n" "$file"
        cat -- "$PROJECT_ROOT/sql/$file"
        printf '\n\n'
    done
}

if [[ "${1:-}" == '--dry-run' ]]; then
    emit_sql
    exit 0
fi

printf 'Resetting project database %s and loading SQL files 01-06.\n' "$DB_NAME"
# One connection means one password prompt; --skip-force stops on SQL errors.
emit_sql | mysql_project
printf 'Starter load finished. Replace TODO SQL before treating this as a completed project.\n'
