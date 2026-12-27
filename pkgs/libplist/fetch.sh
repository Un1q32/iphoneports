#!/bin/sh
. ../../files/dllib.sh
ver='2.9.1'
dlsrc \
    "https://github.com/libimobiledevice/libplist/releases/download/$ver/libplist-$ver.tar.bz2" \
    "libplist-$ver.tar.bz2" \
    6ce6f44bcf2127399c3613ecdb79691f3ec71692ce8e8938f1bee9420b8bd355 \
    "libplist-$ver"
