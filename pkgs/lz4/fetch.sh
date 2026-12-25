#!/bin/sh
. ../../files/dllib.sh
ver='1.12.0'
dlsrc \
    "https://github.com/lz4/lz4/archive/refs/tags/v$ver.tar.gz" \
    "lz4-$ver.tar.gz" \
    90da509d3f0e5d4c6457ab1046a32c986a8e0785ab899086df1cffbcc2220954 \
    "lz4-$ver"
