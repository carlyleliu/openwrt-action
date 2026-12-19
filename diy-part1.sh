#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#

# ============ 1. 先删掉 lede 默认 feeds 里可能已有的 helloworld，避免重名 ============
sed -i '/helloworld/d' feeds.conf.default

# ============ 2. 科学上网 ============
echo 'src-git helloworld https://github.com/fw876/helloworld.git' >>feeds.conf.default
echo 'src-git passwall_pkg https://github.com/xiaorouji/openwrt-passwall2' >>feeds.conf.default
echo 'src-git openclash https://github.com/vernesong/OpenClash' >>feeds.conf.default

# ============ 3. Docker 全家桶 ============
echo 'src-git dockerman https://github.com/lisaac/luci-app-dockerman' >>feeds.conf.default

# ============ 4. kenzok8 合集（只留 small-package，包含 argon/alist/adguardhome 等，避免重复） ============
echo 'src-git small8 https://github.com/kenzok8/small-package' >>feeds.conf.default

# ============ 5. 网络优化 fullconenat ============
echo 'src-git fullconenat https://github.com/chenhui982003/fullconenat' >>feeds.conf.default

echo "==== feeds.conf.default ===="
cat feeds.conf.default
