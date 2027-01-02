#!/usr/bin/env bash
set -euo pipefail

source_dir="${1:?usage: debug-resolve.sh <openwrt-source-dir> <package> <mode>}"
package="${2:?usage: debug-resolve.sh <openwrt-source-dir> <package> <mode>}"
mode="${3:?usage: debug-resolve.sh <openwrt-source-dir> <package> <mode>}"

if [[ ! "$package" =~ ^[A-Za-z0-9_+./-]+$ || "$package" == *".."* ]]; then
    echo "error: invalid package name: $package" >&2
    exit 1
fi
if [[ "$mode" != "compile" && "$mode" != "host-compile" ]]; then
    echo "error: invalid mode: $mode" >&2
    exit 1
fi

package="${package%/host/compile}"
package="${package%/host/clean}"
package="${package%/compile}"
package="${package%/host-compile}"
package="${package%/clean}"
package="${package%/host-clean}"
package="${package%/}"

if [[ "$package" =~ ^feeds/([^/]+)/([^/]+)$ ]]; then
    package="package/feeds/${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
elif [[ "$package" =~ ^feeds/([^/]+)/[^/]+/([^/]+)$ ]]; then
    package="package/feeds/${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
fi

candidates=()
if [[ "$package" == */* ]]; then
    candidates=("$package")
else
    while IFS= read -r dir; do
        candidates+=("${dir#"$source_dir"/}")
    done < <(find "$source_dir/package" -maxdepth 3 \
        \( -type d -o -type l \) -name "$package" 2>/dev/null | sort)
fi

matches=()
for candidate in "${candidates[@]}"; do
    if [[ -f "$source_dir/$candidate/Makefile" ]]; then
        matches+=("$candidate")
    fi
done

if [[ "${#matches[@]}" -eq 0 ]]; then
    echo "error: package not found: $package" >&2
    exit 1
fi
if [[ "${#matches[@]}" -gt 1 ]]; then
    echo "error: package name is ambiguous, use a path:" >&2
    printf '  %s\n' "${matches[@]}" >&2
    exit 1
fi

if [[ "$mode" == "host-compile" ]]; then
    echo "${matches[0]}/host/compile"
else
    echo "${matches[0]}/compile"
fi
