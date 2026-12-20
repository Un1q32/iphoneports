#!/bin/sh
. ../../files/dllib.sh
ver='1.27.0'
dlsrc \
    "https://github.com/ngtcp2/ngtcp2/releases/download/v$ver/ngtcp2-$ver.tar.xz" \
    "ngtcp2-$ver.tar.xz" \
    47a45831928b84f6829834326820b25ecc5728a4971dd1b0cbd7dd4aed99c4d7 \
    "ngtcp2-$ver"
