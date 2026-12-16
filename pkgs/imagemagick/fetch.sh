#!/bin/sh
. ../../files/dllib.sh
ver='7.1.2-38'
dlsrc \
    "https://github.com/ImageMagick/ImageMagick/archive/refs/tags/$ver.tar.gz" \
    "imagemagick-$ver.tar.gz" \
    87b7fa4c3190143d77acf1ecf0006f2ac8b492bccbab018f7189ed0cc82e1605 \
    "ImageMagick-$ver"
