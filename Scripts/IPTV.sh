#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY
#
# IPTV 机顶盒修复（源: jzhou404gmail/ponwrt fork 的 IPTV 相关改动）
# 调用位置：WRT-CORE.yml -> Custom Packages 步骤，当前目录为 ./wrt（已 feeds update/install）
#
# 做两件事：
#   1) 把 base-files overlay 注入 ./package/base-files/files/
#      - 组播 VLAN 端口关闭 MAC 学习（99-iptv-mc-nolearn / iptv-stb / iptv-stb-watchdog /
#        iptv-stb-fix），修机顶盒报 2001「检测到网络不可达」
#      - lib/upgrade/keep.d/iptv-stb：sysupgrade 保留这套修复脚本
#   2) 给 feeds/pon_userspace/luci-app-iptv 打补丁：
#      - 新增 iptv_ip（br-iptv 本地地址，默认 172.16.200.1），iptv-apply 校验并下发
#      - 让 udpxy/omcproxy 的 IGMP 源地址有本机地址可用

set -euo pipefail

IPTV_SRC="${GITHUB_WORKSPACE:-.}/IPTV"
[ -d "$IPTV_SRC" ] || exit 0
[ -d ./package/base-files/files ] || {
	echo "IPTV: ./package/base-files/files not found (cwd=$(pwd))" >&2
	exit 1
}

# 1) base-files overlay
cp -a "$IPTV_SRC/base-files/." ./package/base-files/files/
chmod 0755 \
	./package/base-files/files/usr/libexec/iptv-stb-fix \
	./package/base-files/files/usr/libexec/iptv-stb-watchdog \
	./package/base-files/files/etc/init.d/iptv-stb \
	./package/base-files/files/etc/hotplug.d/iface/99-iptv-mc-nolearn \
	./package/base-files/files/etc/uci-defaults/99-iptv-stb-enable
echo "IPTV: base-files overlay applied"

# 2) luci-app-iptv feed patch
IPTV_FEED=./feeds/pon_userspace
IPTV_APP="$IPTV_FEED/luci-app-iptv"
[ -d "$IPTV_APP" ] || {
	echo "IPTV: $IPTV_APP not found (feeds update/install failed?)" >&2
	exit 1
}

if grep -q "iptv_ip" "$IPTV_APP/root/usr/libexec/iptv-apply"; then
	echo "IPTV: luci-app-iptv patch already applied"
else
	patch -d "$IPTV_FEED" -p1 --forward --no-backup-if-mismatch \
		< "$IPTV_SRC/patches/0001-luci-app-iptv-give-br-iptv-an-address-for-udpxy-and-igmp.patch"
	chmod 0755 "$IPTV_APP/root/usr/libexec/iptv-apply"
	grep -q "iptv_ip" "$IPTV_APP/root/usr/libexec/iptv-apply"
	echo "IPTV: luci-app-iptv patched (iptv_ip)"
fi
