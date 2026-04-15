#!/bin/bash

OPENWRT_RELEASE="v25.12.2"
INCLUDE_MTK_OPENWRT_FEEDS=false

git clone -b ${OPENWRT_RELEASE} https://github.com/openwrt/openwrt.git
pushd openwrt
git reset HEAD --hard
git clean -fd

if [ "$INCLUDE_MTK_OPENWRT_FEEDS" = true ]; then
    echo "src-git mtk_openwrt_feed https://git01.mediatek.com/openwrt/feeds/mtk-openwrt-feeds" >> feeds.conf.default
fi

./scripts/feeds update -a
./scripts/feeds install -a

if [ "$INCLUDE_MTK_OPENWRT_FEEDS" = true ]; then
    pushd feeds/mtk_openwrt_feed
    git reset HEAD --hard
    git clean -fd
    popd

    cp -af ./feeds/mtk_openwrt_feed/25.12/files/* .
    cp -af ./feeds/mtk_openwrt_feed/tools .
    
    for file in $(find ./feeds/mtk_openwrt_feed/25.12/patches-base -name "*.patch" | sort); do 
        patch -s -f -p1 -i ${file} || echo "ERREUR critique sur le patch : $file"
    done
    for file in $(find ./feeds/mtk_openwrt_feed/25.12/patches-feeds -name "*.patch" | sort); do 
        patch -s -f -p1 -i ${file} || echo "ERREUR critique sur le patch : $file"
    done
fi

cp ../mt6000.config .config
make defconfig download clean world -j$(nproc)