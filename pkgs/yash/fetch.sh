#!/bin/sh
. ../../files/dllib.sh
ver='2.62'
dlsrc \
    "https://github.com/magicant/yash/archive/refs/tags/$ver.tar.gz" \
    "yash-$ver.tar.gz" \
    c42f8f34f644ef7109f88c6f88deb4d58308db1b4b10cf360ec8c7d31f0d5f1e \
    "yash-$ver"
