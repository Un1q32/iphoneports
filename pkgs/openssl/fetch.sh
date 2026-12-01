#!/bin/sh
. ../../files/dllib.sh
ver='4.0.4'
dlsrc \
    "https://github.com/openssl/openssl/releases/download/openssl-$ver/openssl-$ver.tar.gz" \
    "openssl-$ver.tar.gz" \
    88224ea8adb1e1802465e2c9095decc7ab8b44b55b9bcf734745bfc2acfa4cd2 \
    "openssl-$ver"
