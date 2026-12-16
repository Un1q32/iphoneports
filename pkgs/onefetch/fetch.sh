#!/bin/sh
. ../../files/dllib.sh
ver='3.4.0'
dlsrc \
    "https://github.com/o2sh/onefetch/archive/refs/tags/$ver.tar.gz" \
    "onefetch-$ver.tar.gz" \
    2f265a3bfbf75a0dbe8bec3a0cb29b89b0f00f9a10473876c7214cefafa9aa3d \
    "onefetch-$ver"
