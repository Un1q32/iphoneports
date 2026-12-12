#!/bin/sh
. ../../files/dllib.sh
ver='2.23.0'
dlsrc \
    "https://github.com/danmar/cppcheck/archive/refs/tags/$ver.tar.gz" \
    "cppcheck-$ver.tar.gz" \
    ea25fe22db2b8570f8a08b38ffd1d669ef08428a84e64a22089e5a9c5a1d17b6 \
    "cppcheck-$ver"
