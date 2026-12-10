#!/usr/bin/env bash
# Execute the project's editable baseline/tuned performance experiment.
set -euo pipefail

source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"

usage() {
    cat <<'USAGE'
Usage: ./scripts/explain.sh [--dry-run | --help]

Runs sql/09_explain.sql against DB_NAME (default: comp345_final_project).
Measured performance results and execution plans are documented in docs/performance.md.
Implement three baseline/tuned query comparisons before using it as evidence.
Use --dry-run to print the template without connecting to MySQL.
USAGE
}

(( $# <= 1 )) || { usage >&2; exit 2; }
case "${1:-}" in
    --help|-h) usage; exit 0 ;;
    --dry-run|'') ;;
    *) usage >&2; exit 2 ;;
esac

validate_database_name
experiment="$PROJECT_ROOT/sql/09_explain.sql"
[[ -r "$experiment" ]] || fail 'Missing or unreadable sql/09_explain.sql.'

if [[ "${1:-}" == '--dry-run' ]]; then
    cat -- "$experiment"
    exit 0
fi

printf 'Running the performance template against %s.\n' "$DB_NAME"
mysql_project "--database=$DB_NAME" < "$experiment"
