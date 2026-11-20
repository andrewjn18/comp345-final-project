#!/usr/bin/env bash
# Shared configuration. Source this file from the entry-point scripts.

PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
DB_NAME="${DB_NAME:-comp345_final_project}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-root}"
MYSQL_BIN="${MYSQL_BIN:-mysql}"

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

validate_database_name() {
    [[ "$DB_NAME" =~ ^[A-Za-z][A-Za-z0-9_]{0,63}$ ]] ||
        fail 'DB_NAME must start with a letter and use at most 64 letters, digits, or underscores.'
    case "$(printf '%s' "$DB_NAME" | tr '[:upper:]' '[:lower:]')" in
        mysql|information_schema|performance_schema|sys)
            fail 'Use a dedicated project database, not a MySQL system database.'
            ;;
    esac
}

mysql_project() {
    command -v "$MYSQL_BIN" >/dev/null 2>&1 ||
        fail 'mysql was not found. Install the MySQL client or set MYSQL_BIN to its executable.'

    local -a options
    options=(--batch --raw --show-warnings --default-character-set=utf8mb4 --skip-force)
    if [[ -n "${MYSQL_LOGIN_PATH:-}" ]]; then
        # Login-path options must precede ordinary client options.
        options=("--login-path=$MYSQL_LOGIN_PATH" "${options[@]}")
    else
        [[ "$DB_PORT" =~ ^[0-9]{1,5}$ ]] || fail 'DB_PORT must be a number from 1 to 65535.'
        (( 10#$DB_PORT >= 1 && 10#$DB_PORT <= 65535 )) ||
            fail 'DB_PORT must be a number from 1 to 65535.'
        options+=("--host=$DB_HOST" "--port=$DB_PORT" "--user=$DB_USER" --password)
    fi

    "$MYSQL_BIN" "${options[@]}" "$@"
}
