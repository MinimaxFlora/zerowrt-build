#!/usr/bin/env bash
set -euo pipefail

source_dir="${1:?usage: cache-restore.sh <openwrt-source-dir> <image>}"
image="${2:?usage: cache-restore.sh <openwrt-source-dir> <image>}"

local_digest=""
if docker image inspect "$image" >/dev/null 2>&1; then
    local_digest="$(docker image inspect \
        -f '{{range .RepoDigests}}{{.}}{{"\n"}}{{end}}' "$image" |
        sed -n 's/.*@//p' | head -n 1)"
fi
remote_digest="$(docker manifest inspect -v "$image" 2>/dev/null |
    grep -o '"digest": *"sha256:[0-9a-f]*"' | head -n 1 |
    grep -o 'sha256:[0-9a-f]*' || true)"

if [[ -n "$local_digest" && "$local_digest" == "$remote_digest" ]]; then
    echo "cache image $image already up to date locally; skipping pull"
elif ! docker pull "$image"; then
    if [[ -n "$local_digest" ]]; then
        echo "pull failed; using local cache image $image"
    else
        echo "no cache image $image yet; continuing with a clean build"
        exit 0
    fi
fi

work_dir="$(mktemp -d "$PWD/.cache-restore.XXXXXX")"
trap 'rm -rf "$work_dir"' EXIT
docker rm -f cache_container >/dev/null 2>&1 || true
docker create --name cache_container "$image" /bin/true >/dev/null
docker export cache_container >"$work_dir/cache_exported.tar"
docker rm cache_container >/dev/null

tar -xf "$work_dir/cache_exported.tar" -C "$work_dir" --wildcards "op_cache_raw_*"
cat "$work_dir"/op_cache_raw_* | tar -I "zstd -T0" -xf - -C "$source_dir"

find "$source_dir/staging_dir" "$source_dir/tmp" -exec touch {} + 2>/dev/null || true
echo "cache restored from $image into $source_dir"
