#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
sed -i 's/192.168.1.1/192.168.8.1/g' package/base-files/files/bin/config_generate

# Modify default theme
[ -f feeds/luci/collections/luci/Makefile ] && sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile
[ -f feeds/luci/collections/luci-light/Makefile ] && sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci-light/Makefile

# Modify hostname (LEDE defaults to 'LEDE', upstream OpenWrt defaults to 'OpenWrt')
sed -i "s/hostname='[^']*'/hostname='CarlyleLiu'/g" package/base-files/files/bin/config_generate

echo "==== Verify config_generate IP & hostname ===="
grep -E "192\.168\.|hostname=" package/base-files/files/bin/config_generate || true

# Fix file conflict between luci-app-tailscale and tailscale under apk
[ -f feeds/packages/net/tailscale/Makefile ] && sed -i '/\/etc\/init\.d\/tailscale/d;/\/etc\/config\/tailscale/d' feeds/packages/net/tailscale/Makefile

# ============================================
# Target: Intel N5105 x86_64
# ============================================
cat >> .config << 'EOF'
CONFIG_TARGET_x86=y
CONFIG_TARGET_x86_64=y
CONFIG_TARGET_x86_64_DEVICE_generic=y
EOF

# ============================================
# 固件分区（N5105 128G SSD 给够空间）
# ============================================
cat >> .config << 'EOF'
CONFIG_TARGET_ROOTFS_PARTSIZE=1024
CONFIG_TARGET_ROOTFS_EXT4FS=y
# CONFIG_TARGET_ROOTFS_SQUASHFS is not set
CONFIG_TARGET_ROOTFS_PUBKEY=y
CONFIG_TARGET_ROOTFS_CPIOGZ=y
CONFIG_TARGET_ROOTFS_INCLUDE_KERNEL=y
CONFIG_TARGET_ROOTFS_INCLUDE_FS=y
CONFIG_TARGET_ROOTFS_PART=y
EOF

# ============================================
# 🐳 Docker 全家桶
# ============================================
cat >> .config << 'EOF'
CONFIG_PACKAGE_docker=y
CONFIG_PACKAGE_dockerd=y
CONFIG_PACKAGE_docker-compose=y
CONFIG_PACKAGE_docker-logrotate=y
CONFIG_PACKAGE_docker-init=y
CONFIG_PACKAGE_luci-app-dockerman=y
CONFIG_PACKAGE_luci-lib-docker=y
CONFIG_PACKAGE_bridge=y
CONFIG_PACKAGE_fuse-overlayfs=y
CONFIG_PACKAGE_pigz=y
EOF

# ============================================
# 📂 网盘
# ============================================
cat >> .config << 'EOF'
CONFIG_PACKAGE_luci-app-alist=y
CONFIG_PACKAGE_luci-app-cloudreve=y
CONFIG_PACKAGE_alist=y
CONFIG_PACKAGE_cloudreve=y
CONFIG_PACKAGE_aria2=y
CONFIG_PACKAGE_luci-app-aria2=y
EOF

# ============================================
# 🌐 内网穿透
# ============================================
cat >> .config << 'EOF'
CONFIG_PACKAGE_luci-app-frpc=y
CONFIG_PACKAGE_frpc=y
CONFIG_PACKAGE_luci-app-zerotier=y
CONFIG_PACKAGE_zerotier=y
CONFIG_PACKAGE_luci-app-tailscale=y
CONFIG_PACKAGE_tailscale=y
CONFIG_PACKAGE_tailscaled=y
EOF

# ============================================
# 🚀 网络优化
# ============================================
cat >> .config << 'EOF'
CONFIG_PACKAGE_luci-app-fullconenat=y
CONFIG_PACKAGE_luci-app-eqos=y
CONFIG_PACKAGE_luci-app-nat66=y
CONFIG_PACKAGE_luci-app-flowoffload=y
CONFIG_PACKAGE_luci-app-sqm=y
CONFIG_PACKAGE_sqm-scripts=y
CONFIG_PACKAGE_tcping=y
CONFIG_PACKAGE_nload=y
EOF

# ============================================
# 🔒 科学上网（PassWall2 为主）
# ============================================
cat >> .config << 'EOF'
CONFIG_PACKAGE_luci-app-passwall2=y
CONFIG_PACKAGE_luci-app-passwall2_I18N_zh-cn=y
CONFIG_PACKAGE_luci-app-passwall2_INCLUDE_NEXT=y
CONFIG_PACKAGE_luci-app-passwall2_INCLUDE_SING_BOX=y
CONFIG_PACKAGE_luci-app-passwall2_INCLUDE_XRAY=y
EOF

# ============================================
# 🧱 去广告 + DNS
# ============================================
cat >> .config << 'EOF'
CONFIG_PACKAGE_luci-app-adguardhome=y
CONFIG_PACKAGE_adguardhome=y
CONFIG_PACKAGE_luci-app-hosts=y
# CONFIG_PACKAGE_dnsmasq is not set
CONFIG_PACKAGE_dnsmasq-full=y
EOF

# ============================================
# 🎨 美化 + 实用工具
# ============================================
cat >> .config << 'EOF'
CONFIG_PACKAGE_luci-theme-argon=y
CONFIG_PACKAGE_luci-app-ttyd=y
CONFIG_PACKAGE_ttyd=y
CONFIG_PACKAGE_luci-app-filetransfer=y
CONFIG_PACKAGE_luci-app-cpufreq=y
CONFIG_PACKAGE_luci-app-upnp=y
CONFIG_PACKAGE_luci-app-nlbwmon=y
CONFIG_PACKAGE_luci-app-vlmcsd=y
EOF

# ===== N5105 + I226 网卡优化 =====
cat >> .config << 'EOF'
CONFIG_PACKAGE_kmod-igc=y
CONFIG_PACKAGE_kmod-ipt-offload=y
CONFIG_PACKAGE_kmod-nft-offload=y
CONFIG_PACKAGE_kmod-mdio-devres=y
CONFIG_PACKAGE_kmod-ptp=y
CONFIG_PACKAGE_ethtool=y
CONFIG_PACKAGE_irqbalance=y
CONFIG_PACKAGE_luci-app-statistics=y
EOF

# ============================================
# 📶 RM520N-GL 5G USB Dongle 专属
# ============================================
cat >> .config << 'EOF'
# 1. USB 核心驱动（必须）
CONFIG_PACKAGE_kmod-usb2=y
CONFIG_PACKAGE_kmod-usb3=y
CONFIG_PACKAGE_kmod-usb-serial=y
CONFIG_PACKAGE_kmod-usb-serial-option=y
CONFIG_PACKAGE_kmod-usb-serial-qualcomm=y
CONFIG_PACKAGE_kmod-usb-acm=y
CONFIG_PACKAGE_kmod-usb-net=y
CONFIG_PACKAGE_kmod-usb-net-rndis=y
CONFIG_PACKAGE_kmod-usb-net-cdc-ether=y

# 2. WWAN 框架（QMI/MBIM）
CONFIG_PACKAGE_kmod-wwan=y
CONFIG_PACKAGE_kmod-qmi_bridge=y
CONFIG_PACKAGE_kmod-cdc_mbim=y
CONFIG_PACKAGE_kmod-mhi-bus=y

# 3. 用户态工具
CONFIG_PACKAGE_uqmi=y
CONFIG_PACKAGE_umbim=y
CONFIG_PACKAGE_curl=y
CONFIG_PACKAGE_jq=y
CONFIG_PACKAGE_atinout=y
CONFIG_PACKAGE_kmod-serial-232=y

# 4. LuCI 界面
CONFIG_PACKAGE_luci-proto-qmi=y
CONFIG_PACKAGE_luci-proto-mbim=y
CONFIG_PACKAGE_luci-proto-ncm=y
CONFIG_PACKAGE_luci-app-sms-tool=y
CONFIG_PACKAGE_sms-tool=y
CONFIG_PACKAGE_luci-app-usb-modem=y
EOF

# ===== Samba 文件共享（N5105 当轻量 NAS）=====
cat >> .config << 'EOF'
# Samba 服务端（4.x 是目前最稳定的版本）
CONFIG_PACKAGE_luci-app-samba4=y
CONFIG_PACKAGE_samba4=y
CONFIG_PACKAGE_samba4-libs=y
CONFIG_PACKAGE_samba4-common=y
CONFIG_PACKAGE_samba4-server=y
CONFIG_PACKAGE_samba4-client=y
EOF

echo "==== diy-part2.sh done, .config prepared ===="
