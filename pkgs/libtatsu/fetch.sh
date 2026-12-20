#!/bin/sh
. ../../files/dllib.sh
ver='1.2.0'
dlsrc \
    "https://github.com/libimobiledevice/libtatsu/releases/download/$ver/libtatsu-$ver.tar.bz2" \
    "libtatsu-$ver.tar.bz2" \
    db7aa8129d942ab176391eb8e175f7bf514fedf738adf7a757e85025bbf28796 \
    "libtatsu-$ver"
