#!/bin/sh
. ../../files/dllib.sh
ver='3.5.0'
dlsrc \
    "https://github.com/o2sh/onefetch/archive/refs/tags/$ver.tar.gz" \
    "onefetch-$ver.tar.gz" \
    6536120c1d5d1a8a4de1aca8da58ed3b38fc8d54dfa93cb09e754cb8a9945fe3 \
    "onefetch-$ver"
