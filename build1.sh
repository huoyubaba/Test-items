#!/bin/bash
# TTYD 免登录
sed -i 's|/bin/login|/bin/login -f root|g' feeds/packages/utils/ttyd/config
# 移除要替换的包（防止冲突）
rm -rf feeds/luci/themes/luci-theme-argon
rm -rf feeds/packages/net/{vsftpd,vlmcsd}
rm -rf feeds/luci/applications/{luci-app-vsftpd,luci-app-vlmcsd,luci-app-arpbind,luci-app-turboacc,luci-app-oaf}
# 移除冲突插件，防止编译失败
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}
rm -rf feeds/luci/applications/luci-app-openclash
rm -rf package/luci-app-qosmate package/qosmate-backend

# Git稀疏克隆（通用函数，别动）
git_sparse_clone() {
  branch="$1" repourl="$2" && shift 2
  git clone --depth=1 -b $branch --single-branch --filter=blob:none --sparse $repourl
  repodir=$(echo $repourl | awk -F '/' '{print $(NF)}')
  cd $repodir && git sparse-checkout set "$@"
  mv -f "$@" ../package/
  cd .. && rm -rf $repodir
}

# 添加插件
git clone --depth=1 https://github.com/ntlf9t/luci-app-easymesh package/luci-app-easymesh

git clone https://github.com/fullcone-nat-nftables/nft-fullcone.git package/nft-fullcone

# 集合插件（kiddin9）
git_sparse_clone main https://github.com/kiddin9/op-packages \
  luci-app-arpbind \
  luci-app-ramfree \
  luci-app-accesscontrol-plus \
  luci-app-vsftpd vsftpd \
  luci-app-vlmcsd vlmcsd \
  luci-app-usb3disable \
  luci-app-usb-printer \
  luci-theme-argon


# 主题 Argon


# oaf应用管理
git_sparse_clone oaf-6.1 https://github.com/huoyubaba/OpenAppFilter \
  luci-app-oaf open-app-filter oaf

# 流量管理
# git clone https://github.com/hudra0/qosmate package/qosmate
# git clone https://github.com/hudra0/luci-app-qosmate package/luci-app-qosmate

git clone https://github.com/hudra0/luci-app-qosmate.git package/luci-app-qosmate
cd package/luci-app-qosmate && git checkout v1.9.0 && cd ../../
mkdir -p package/qosmate-backend
git clone https://github.com/hudra0/qosmate.git package/qosmate-backend/src
cd package/qosmate-backend/src && git checkout v1.9.0 && cd ../../..
cat > package/qosmate-backend/Makefile <<'EOF'
include $(TOPDIR)/rules.mk
PKG_NAME:=qosmate-backend
PKG_VERSION:=1.9.0
PKG_RELEASE:=1
PKG_MAINTAINER:=hudra0
PKG_LICENSE:=GPL-3.0-or-later
include $(INCLUDE_DIR)/package.mk
define Package/qosmate-backend
  SECTION:=net
  CATEGORY:=Network
  TITLE:=QoSmate Backend (prebuilt offline 1.9)
  DEPENDS:=+ip-full +tc-full +jq +luci-lib-jsonc +kmod-sched-cake +kmod-sched-ctinfo +kmod-ifb +kmod-veth +kmod-netem
endef
define Package/qosmate-backend/description
  Preinstalled qosmate main script/service, skip mandatory online fetch on first boot.
endef
define Build/Compile
endef
define Package/qosmate-backend/install
	$(CP) ./src/etc/* $(1)/etc/
endef
$(eval $(call BuildPackage,qosmate-backend))
EOF

# 应用 管理

