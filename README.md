# 高质量<免费>交流群

> **本分支说明**（基于 [VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI) 修改）
>
> - 仅编译 **huasifei_wh3000-emmc**（华思飞 WH3000 eMMC）一个型号，配置见 `Config/WH3000-USB.txt`。
> - **除 USB 相关驱动与猫点饭主题外，固件其余配置与构建流程均与上游 [VIKINGYFY/OpenWRT-CI](https://github.com/VIKINGYFY/OpenWRT-CI) 保持一致**（科学插件为上游 `luci-app-homeproxy`，`Config/GENERAL.txt`、`Scripts/` 基础逻辑及 `.github/workflows/WRT-CORE.yml` 与上游一致）。
> - 增加 USB 主控驱动及 USB 连接随身 WiFi / USB 网卡 / USB 4G-5G 模块所需依赖（RNDIS、ECM、NCM、MBIM、QMI、usb-modeswitch、luci-proto-* 等）。
> - 默认 LuCI 主题改为**猫点饭（Maofan）**，源码来自 `huladabang/luci-theme-maofan`，并集成 `luci-app-maofan`、`maofan-data`、`maofan-stun` 与 `nlbwmon`。
> - 其它型号的 workflow 与 Config 已删除，仅保留 `MTK-ALL`（WH3000 编译）、`AIROHA-ALL`（XG-040G-MD 编译）、`WRT-TEST`（仅生成配置）、`Auto-Clean`、`Cache-Clean`。


## XG-040G-MD（AN7581）构建说明

> - 新增 `Config/XG-040G-MD.txt` 与 `.github/workflows/AIROHA-ALL.yml`：仅编译 **Nokia XG-040G-MD (UBI)** 一个型号（`nokia_xg-040g-md-ubi`）。
> - 插件配置沿用上游 `Config/GENERAL.txt`（插件清单参照 VIKINGYFY/OpenWRT-CI）；NIKKI 及其依赖、Zashboard 面板与 GeoX 离线数据独立写在 `Config/XG-040G-MD.txt`，由 `Scripts/Nikki.sh` 仅在 `WRT_CONFIG=XG-040G-MD` 时注入（不使用 passwall / homeproxy）。
> - IPTV 修复沿用 jzhou404gmail/ponwrt fork：
>   - `IPTV/base-files/`：组播 VLAN 端口关闭 MAC 学习（`99-iptv-mc-nolearn`、`iptv-stb`、`iptv-stb-watchdog`、`iptv-stb-fix`）及 sysupgrade 保留清单，修复 IPTV 机顶盒报 2001「网络不可达」；
>   - `IPTV/patches/`：`luci-app-iptv` 补丁，新增 `iptv_ip`（默认 `172.16.200.1`）作为 br-iptv 的本地地址并做 IPv4 校验；
>   - `Scripts/IPTV.sh`：由 `Scripts/Handles.sh` 仅在 `WRT_CONFIG=XG-040G-MD` 时于 `Custom Packages` 阶段执行（注入 base-files 并套 feed 补丁）；
>   - `Config/XG-040G-MD.txt` 增加 `CONFIG_PACKAGE_ip-bridge=y`（修复脚本依赖 iproute2 的 `bridge` 命令）。

[IPQ技术讨论群](https://qm.qq.com/q/v7nMhzB4oU)

# 高质量<付费>中转站

[Krill-Code](https://www.krill-code.com/register?invite=959NHQCZGT)

# 本地编译器

https://github.com/VIKINGYFY/OWRT-Tools.git

# 自用修改版插件

https://github.com/VIKINGYFY/packages.git

# OpenWRT-CI

官方版：

https://github.com/immortalwrt/immortalwrt.git

自用版：

https://github.com/VIKINGYFY/immortalwrt.git

# U-BOOT

高通版-沉心：

https://github.com/chenxin527/uboot-qsdk12.5-build.git

高通版-小猪：

https://github.com/1980490718/u-boot-2016.git

联发科-全新版：

https://github.com/VIKINGYFY/UBOOT-CI/releases

联发科-官方版：

https://drive.wrt.moe/uboot/mediatek

# 固件简要说明

固件每天早上5点自动编译。

固件信息里的时间为编译开始的时间，方便核对上游源码提交时间。

MEDIATEK系列、QUALCOMMAX系列、ROCKCHIP系列、X86系列。

# 目录简要说明

workflows——自定义CI配置

Scripts——自定义脚本

Config——自定义配置

## Star History

<a href="https://www.star-history.com/?repos=vikingyfy%2Fopenwrt-ci&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&theme=light&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&legend=top-left" />
 </picture>
</a>
