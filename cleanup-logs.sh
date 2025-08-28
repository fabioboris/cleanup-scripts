#!/bin/bash

DAYS="${DAYS:-30}"
LOG_FOLDERS=("log" "logs" "tmp" "temp")

show_help() {
    cat << EOF
Usage: $0 [OPTIONS] <DIRECTORY>

OPTIONS:
  -d N    Keep files from the last N days (default: 30)
  -h      Show this help

EXAMPLES:
  $0 /path/to/project
  $0 -d 7 /path/to/project
  DAYS=15 $0 /path/to/project
EOF
}

log() {
    echo "$1"
}

warning() {
    echo "[WARNING]: $1"
}

error() {
    echo "[ERROR]: $1" >&2
    show_help
    exit 1
}

while getopts "d:h" opt; do
    case $opt in
        d) DAYS="$OPTARG" ;;
        h) show_help; exit 0 ;;
        *) show_help; exit 1 ;;
    esac
done
shift $((OPTIND-1))

BASE_DIR="$1"
[ -z "$BASE_DIR" ] && { error "Directory required"; }
[ ! -d "$BASE_DIR" ] && { error "Directory does not exist: $BASE_DIR"; }
[[ ! "$DAYS" =~ ^[0-9]+$ ]] && { error "DAYS must be a positive number"; }

log "Cleaning files older than $DAYS days in: $BASE_DIR"

total_deleted=0
folders_processed=0

for folder_name in "${LOG_FOLDERS[@]}"; do
    while IFS= read -r -d '' folder_path; do
        folders_processed=$((folders_processed + 1))

        deleted=$(find "$folder_path" -type f -mtime +$DAYS -delete -print 2>/dev/null | wc -l)

        if [ "$deleted" -gt 0 ]; then
            log "$folder_path: $deleted files removed"
            total_deleted=$((total_deleted + deleted))
        fi

    done < <(find "$BASE_DIR" -type d -name "$folder_name" -print0 2>/dev/null)
done

if [ $folders_processed -eq 0 ]; then
    warning "No log folders found"
else
    log "Completed! $total_deleted files removed from $folders_processed folders"
fi
