#!/bin/bash
# SPDX-License-Identifier: MIT
# NIKKI 离线资源：默认外部控制面板（Zashboard）与 Geo 数据（GeoSite/GeoIP/ASN）
# 调用位置：WRT-CORE.yml -> Custom Packages（由 Scripts/Packages.sh 调用），当前目录为 ./wrt

set -euo pipefail

PACKAGE_DIR="./package"
[ -d "$PACKAGE_DIR" ] || { echo "Nikki assets: $PACKAGE_DIR not found (cwd=$(pwd))" >&2; exit 1; }

NIKKI_UI_PKG="$PACKAGE_DIR/nikki-zashboard"
NIKKI_GEO_PKG="$PACKAGE_DIR/nikki-geodata"
NIKKI_UI_URL="${NIKKI_UI_URL:-https://github.com/Zephyruso/zashboard/archive/ced644b8e304f1aff66a39637e58c44bcf638cc2.zip}"
GEO_BASE_URL="${GEO_BASE_URL:-https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

fetch() {
	local url="$1"
	local dest="$2"

	mkdir -p "$(dirname "$dest")"
	curl -fsSL --retry 3 --retry-delay 2 --retry-all-errors --connect-timeout 20 -o "${dest}.tmp" "$url"
	mv -f "${dest}.tmp" "$dest"
}

# 1) 默认外部控制面板：Zashboard（与 nikki 默认 ui_url 同源，固定到 gh-pages 提交）
rm -rf "$NIKKI_UI_PKG"
mkdir -p "$NIKKI_UI_PKG/files/ui"
fetch "$NIKKI_UI_URL" "$TMP_DIR/zashboard.zip"
unzip -q "$TMP_DIR/zashboard.zip" -d "$TMP_DIR/zashboard"
shopt -s nullglob
ZASHBOARD_DIRS=("$TMP_DIR"/zashboard/*/)
shopt -u nullglob
[ "${#ZASHBOARD_DIRS[@]}" -eq 1 ] || { echo "Nikki assets: unexpected Zashboard archive layout" >&2; exit 1; }
cp -a "${ZASHBOARD_DIRS[0]%/}/." "$NIKKI_UI_PKG/files/ui/"
[ -f "$NIKKI_UI_PKG/files/ui/index.html" ] || { echo "Nikki assets: Zashboard index.html missing" >&2; exit 1; }

cat > "$NIKKI_UI_PKG/Makefile" <<'EOF'
include $(TOPDIR)/rules.mk

PKG_NAME:=nikki-zashboard
PKG_VERSION:=2026.12.22
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKGARCH:=all

include $(INCLUDE_DIR)/package.mk

define Package/nikki-zashboard
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Zashboard external control panel for Nikki
  DEPENDS:=+nikki
endef

define Build/Compile
endef

define Package/nikki-zashboard/install
	$(INSTALL_DIR) $(1)/etc/nikki/run/ui
	$(CP) $(CURDIR)/files/ui/. $(1)/etc/nikki/run/ui/
endef

$(eval $(call BuildPackage,nikki-zashboard))
EOF

# 2) Geo 数据：与 Mihomo 默认 geox-url 对应，放到 Nikki 的 -d 目录 /etc/nikki/run
rm -rf "$NIKKI_GEO_PKG"
mkdir -p "$NIKKI_GEO_PKG/files/geodata"
fetch "$GEO_BASE_URL/geosite.dat" "$NIKKI_GEO_PKG/files/geodata/GeoSite.dat"
fetch "$GEO_BASE_URL/geoip.dat" "$NIKKI_GEO_PKG/files/geodata/GeoIP.dat"
fetch "$GEO_BASE_URL/geoip.metadb" "$NIKKI_GEO_PKG/files/geodata/geoip.metadb"
fetch "$GEO_BASE_URL/GeoLite2-ASN.mmdb" "$NIKKI_GEO_PKG/files/geodata/ASN.mmdb"

cat > "$NIKKI_GEO_PKG/Makefile" <<'EOF'
include $(TOPDIR)/rules.mk

PKG_NAME:=nikki-geodata
PKG_VERSION:=2026.12.22
PKG_RELEASE:=1
PKG_LICENSE:=GPL-3.0-or-later
PKGARCH:=all

include $(INCLUDE_DIR)/package.mk

define Package/nikki-geodata
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Offline GeoX databases for Nikki / Mihomo
  DEPENDS:=+nikki
endef

define Build/Compile
endef

define Package/nikki-geodata/install
	$(INSTALL_DIR) $(1)/etc/nikki/run
	$(CP) $(CURDIR)/files/geodata/. $(1)/etc/nikki/run/
endef

$(eval $(call BuildPackage,nikki-geodata))
EOF

echo "Nikki assets: Zashboard $(du -sh "$NIKKI_UI_PKG/files/ui" | cut -f1), GeoX $(du -sh "$NIKKI_GEO_PKG/files/geodata" | cut -f1)"
