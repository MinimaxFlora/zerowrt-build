#!/usr/bin/env bash
set -euo pipefail

target="${1:?usage: config.sh <target>}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root/openwrt"

case "$target" in
x86_64)
    printf '%s\n' CONFIG_TARGET_x86=y CONFIG_TARGET_x86_64=y \
        CONFIG_TARGET_x86_64_DEVICE_generic=y >.config
    ;;
mediatek_filogic)
    printf '%s\n' CONFIG_TARGET_mediatek=y CONFIG_TARGET_mediatek_filogic=y \
        CONFIG_TARGET_mediatek_filogic_DEVICE_ruijie_rg-x60-new=y >.config
    ;;
qualcommax|qualcommax_ipq60xx)
    printf '%s\n' CONFIG_TARGET_qualcommax=y CONFIG_TARGET_qualcommax_ipq60xx=y \
        CONFIG_TARGET_qualcommax_ipq60xx_DEVICE_linksys_mr7500=y \
        CONFIG_ATH11K_NSS_WIFI=y CONFIG_PACKAGE_nss-firmware-ipq60xx=y >.config
    ;;
qualcommax_ipq807x)
    printf '%s\n' CONFIG_TARGET_qualcommax=y CONFIG_TARGET_qualcommax_ipq807x=y \
        CONFIG_TARGET_qualcommax_ipq807x_DEVICE_aliyun_ap8220=y \
        CONFIG_ATH11K_NSS_WIFI=y CONFIG_PACKAGE_nss-firmware-ipq807x=y >.config
    ;;
qualcommbe|qualcommbe_ipq53xx)
    printf '%s\n' CONFIG_TARGET_qualcommbe=y CONFIG_TARGET_qualcommbe_ipq53xx=y \
        CONFIG_TARGET_qualcommbe_ipq53xx_DEVICE_xiaomi_be6500=y >.config
    ;;
qualcommbe_ipq95xx)
    printf '%s\n' CONFIG_TARGET_qualcommbe=y CONFIG_TARGET_qualcommbe_ipq95xx=y \
        CONFIG_TARGET_qualcommbe_ipq95xx_DEVICE_arista_c-460=y >.config
    ;;
*)
    echo "unknown target: $target" >&2
    exit 1
    ;;
esac
printf '%s\n' CONFIG_PACKAGE_luci=y CONFIG_ALL_KMODS=y \
    CONFIG_ALL_NONSHARED=y CONFIG_USE_LTO=y \
    CONFIG_USE_MOLD=y >>.config
make defconfig
grep -E "CONFIG_LINUX_7_4|CONFIG_ALL_KMODS|CONFIG_ALL_NONSHARED|CONFIG_USE_LTO|CONFIG_USE_MOLD" .config
