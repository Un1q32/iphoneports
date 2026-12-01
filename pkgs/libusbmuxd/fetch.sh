#!/bin/sh
. ../../files/dllib.sh
ver='2.1.1'
dlsrc \
    "https://github.com/libimobiledevice/libusbmuxd/releases/download/$ver/libusbmuxd-$ver.tar.bz2" \
    "libusbmuxd-$ver.tar.bz2" \
    5546f1aba1c3d1812c2b47d976312d00547d1044b84b6a461323c621f396efce \
    "libusbmuxd-$ver"
