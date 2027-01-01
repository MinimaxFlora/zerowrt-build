#!/usr/bin/env bash
set -euo pipefail

source_dir="${1:?usage: cache-save.sh <openwrt-source-dir> <image>}"
image="${2:?usage: cache-save.sh <openwrt-source-dir> <image>}"

for dir in build_dir staging_dir dl; do
    if [[ ! -d "$source_dir/$dir" ]]; then
        echo "error: $source_dir/$dir missing; compile tools and toolchain first" >&2
        exit 1
    fi
done

find "$source_dir/dl" -type f -exec touch -t 200001010000 {} +

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

tar -I "zstd -T0 -10" -cf - -C "$source_dir" build_dir staging_dir dl |
    split -a 3 -d -b 5000M - "$work_dir/op_cache_raw_"

{
    echo "FROM scratch"
    count=1
    for chunk in "$work_dir"/op_cache_raw_*; do
        mkdir -p "$work_dir/layer$count"
        mv "$chunk" "$work_dir/layer$count/"
        echo "COPY layer$count /"
        count=$((count + 1))
    done
} >"$work_dir/Dockerfile"

docker build --provenance=false --sbom=false -t "$image" "$work_dir"
docker push "$image"
docker rmi "$image" -f >/dev/null || true
echo "cache saved to $image"
