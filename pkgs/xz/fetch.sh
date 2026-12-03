#!/bin/sh
. ../../files/dllib.sh
ver='5.8.5'
dlsrc \
    "https://github.com/tukaani-project/xz/releases/download/v$ver/xz-$ver.tar.xz" \
    "xz-$ver.tar.gz" \
    753b33d20371fc0765e202763ef7771000b255fcb0b73951cf8c2baa86be47d2 \
    "xz-$ver"
