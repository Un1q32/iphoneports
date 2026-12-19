#!/bin/sh
. ../../files/dllib.sh
ver='4.5.2'
dlsrc \
    "https://github.com/Kitware/CMake/archive/refs/tags/v$ver.tar.gz" \
    "cmake-$ver.tar.gz" \
    a507fbbcf88599f96e6f3469abde560e4c5790219ac45fb697fe4be8cf6bb87e \
    "CMake-$ver"
