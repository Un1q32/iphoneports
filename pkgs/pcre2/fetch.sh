#!/bin/sh
. ../../files/dllib.sh
ver='10.50'
dlsrc \
    "https://github.com/PCRE2Project/pcre2/releases/download/pcre2-$ver/pcre2-$ver.tar.bz2" \
    "pcre2-$ver.tar.bz2" \
    7fab184d17d8f24f52deb4eb3782af7484541913cbc75295c5d292b1cf9e1a1d \
    "pcre2-$ver"
