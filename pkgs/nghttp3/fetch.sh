#!/bin/sh
. ../../files/dllib.sh
ver='1.20.0'
dlsrc \
    "https://github.com/ngtcp2/nghttp3/releases/download/v$ver/nghttp3-$ver.tar.xz" \
    "nghttp3-$ver.tar.xz" \
    f1a1e398cf4351e9f9949165cb8e5051888762e1c69dc0b0d47deb348d1d7864 \
    "nghttp3-$ver"
