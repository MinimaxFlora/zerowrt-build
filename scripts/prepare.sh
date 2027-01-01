#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_dir="$repo_root/openwrt"

rm -rf "$source_dir"
git clone --single-branch --filter=blob:none --branch zerowrt-25.12 \
    https://github.com/zerowrt/zerowrt.git "$source_dir"
(
    cd "$source_dir"
    ./scripts/feeds update -a
    ./scripts/feeds install -a
)
for repo in "$source_dir" "$source_dir"/feeds/*; do
    if [[ -d "$repo/.git" ]] &&
        [[ "$(git -C "$repo" rev-parse --is-shallow-repository)" == "true" ]]; then
        git -C "$repo" fetch --unshallow --filter=blob:none origin \
            "$(git -C "$repo" rev-parse --abbrev-ref HEAD)"
    fi
done
python3 "$repo_root/scripts/restore-mtime.py" "$source_dir"
