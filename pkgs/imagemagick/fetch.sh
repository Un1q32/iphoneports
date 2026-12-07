#!/bin/sh
. ../../files/dllib.sh
ver='7.1.2-37'
dlsrc \
    "https://github.com/ImageMagick/ImageMagick/archive/refs/tags/$ver.tar.gz" \
    "imagemagick-$ver.tar.gz" \
    197726f9d5834a74efcf31846edcada92ff9a939045916c1a2b267d5830fadb0 \
    "ImageMagick-$ver"
