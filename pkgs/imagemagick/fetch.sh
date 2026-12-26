#!/bin/sh
. ../../files/dllib.sh
ver='7.1.2-39'
dlsrc \
    "https://github.com/ImageMagick/ImageMagick/archive/refs/tags/$ver.tar.gz" \
    "imagemagick-$ver.tar.gz" \
    963130f248a8282fc5caa3cb65b1dada8cd6092229b08976839a24c9ee5a5f74 \
    "ImageMagick-$ver"
