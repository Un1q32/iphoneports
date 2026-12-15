#!/bin/sh
. ../../files/dllib.sh
ver='1.9.8'
dlsrc \
    "https://github.com/libgit2/libgit2/archive/refs/tags/v$ver.tar.gz" \
    "libgit2-$ver.tar.gz" \
    392a850a06ae1810364c0bbdf0c7c25c969a0b9191455a44c256b8c65d4fa4ff \
    "libgit2-$ver"
