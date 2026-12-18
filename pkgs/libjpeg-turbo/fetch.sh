#!/bin/sh
. ../../files/dllib.sh
ver='3.2.2'
dlsrc \
    "https://github.com/libjpeg-turbo/libjpeg-turbo/archive/refs/tags/$ver.tar.gz" \
    "libjpeg-turbo-$ver.tar.gz" \
    4472c52069c5e42ceb073ecf56cfb88c832227c7e04a6d2b53fe32cd47c7e4d9 \
    "libjpeg-turbo-$ver"
