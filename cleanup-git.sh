#!/bin/bash

BASE_DIR="${1:-.}"
QUIET_MODE="${QUIET:-false}"

log() {
    [ "$QUIET_MODE" != "true" ] && echo "[INFO]: $1"
}

warning() {
    echo "[WARNING]: $1"
}

error() {
    echo "[ERROR]: $1" >&2
    exit 1
}

[ ! -d "$BASE_DIR" ] && error "Directory does not exist: $BASE_DIR"

log "Searching for Git repositories in: $(realpath "$BASE_DIR")"

repos_found=0
repos_cleaned=0

while IFS= read -r -d '' gitdir; do
    repo_dir="$(dirname "$gitdir")"
    repos_found=$((repos_found + 1))

    log "Optimizing: ${repo_dir##*/}"

    if (cd "$repo_dir" && git gc --prune=now --aggressive --quiet 2>/dev/null); then
        repos_cleaned=$((repos_cleaned + 1))
    else
        warning "Failed to optimize: $repo_dir"
    fi
done < <(find "$BASE_DIR" -type d -name ".git" -print0 2>/dev/null)

if [ $repos_found -eq 0 ]; then
    warning "No Git repositories found"
else
    log "Completed! $repos_cleaned of $repos_found repositories optimized"
fi
