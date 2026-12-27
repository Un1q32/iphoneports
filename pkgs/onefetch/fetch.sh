#!/bin/sh
. ../../files/dllib.sh
ver='3.6.0'
dlsrc \
    "https://github.com/o2sh/onefetch/archive/refs/tags/$ver.tar.gz" \
    "onefetch-$ver.tar.gz" \
    116492e31d24e9f3a69701c6ab2774cb8a43deeadb72aa7d953ec9f0f91a074b \
    "onefetch-$ver"
