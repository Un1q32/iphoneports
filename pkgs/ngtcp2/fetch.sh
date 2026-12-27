#!/bin/sh
. ../../files/dllib.sh
ver='1.27.1'
dlsrc \
    "https://github.com/ngtcp2/ngtcp2/releases/download/v$ver/ngtcp2-$ver.tar.xz" \
    "ngtcp2-$ver.tar.xz" \
    efca0b48921a3228f09d902680779654e3b0f96d8bd171f3d38107936d6067b4 \
    "ngtcp2-$ver"
