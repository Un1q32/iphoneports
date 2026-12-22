#!/bin/sh
. ../../files/dllib.sh
ver='2.9.0'
dlsrc \
    "https://github.com/libimobiledevice/libplist/releases/download/$ver/libplist-$ver.tar.bz2" \
    "libplist-$ver.tar.bz2" \
    4319a1c0941d8f6613246d107943a153b54cc0cfc55ae40ab735a1fe253b915e \
    "libplist-$ver"
