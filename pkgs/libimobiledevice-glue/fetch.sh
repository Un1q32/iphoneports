#!/bin/sh
. ../../files/dllib.sh
ver='1.4.0'
dlsrc \
    "https://github.com/libimobiledevice/libimobiledevice-glue/releases/download/$ver/libimobiledevice-glue-$ver.tar.bz2" \
    "libimobiledevice-glue-$ver.tar.bz2" \
    45904c8efa24e94f2dec1a13bb157daf894c76719d791b9ec12767eb1487a23b \
    "libimobiledevice-glue-$ver"
