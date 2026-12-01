#!/bin/sh
. ../../files/dllib.sh
ver='7.1.2-36'
dlsrc \
    "https://github.com/ImageMagick/ImageMagick/archive/refs/tags/$ver.tar.gz" \
    "imagemagick-$ver.tar.gz" \
    5ba807e38a6bcb7c3c96a166485e270c5017aaa6b166f0440dc4b2badf6e6167 \
    "ImageMagick-$ver"
